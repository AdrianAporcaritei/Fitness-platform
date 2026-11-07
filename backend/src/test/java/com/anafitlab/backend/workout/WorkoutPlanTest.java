package com.anafitlab.backend.workout;

import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.nullValue;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Instant;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.UUID;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.TestFixtures;
import com.jayway.jsonpath.JsonPath;

class WorkoutPlanTest extends IntegrationTestBase {

	private static final String BENCH = "e0000000-0000-4000-8000-000000000001";

	private static final String UNKNOWN = "11111111-1111-4111-8111-111111111111";

	private static final String BASE = "/api/v1/coach/workout-plans";

	@Autowired
	MockMvc mockMvc;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	JdbcTemplate jdbc;

	private AppUser coach(String email) {
		return fixtures.user(Role.COACH, UserStatus.ACTIVE, email);
	}

	private ResultActions send(AppUser actor, HttpMethod method, String path, String json) throws Exception {
		MockHttpServletRequestBuilder request = MockMvcRequestBuilders.request(method, path);
		if (actor != null) {
			request.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor));
		}
		if (json != null) {
			request.contentType(MediaType.APPLICATION_JSON).content(json);
		}
		return mockMvc.perform(request);
	}

	private static String plan(String name) {
		return "{\"name\":\"" + name + "\"}";
	}

	private String create(AppUser actor, String name) throws Exception {
		String response = send(actor, HttpMethod.POST, BASE, plan(name)).andExpect(status().isCreated()).andReturn()
			.getResponse().getContentAsString();
		return JsonPath.read(response, "$.id");
	}

	/** A plan workout with one exercise and one set, inserted directly; createdAt orders it within its day. */
	private UUID addCopy(String planId, UUID id, String name, int dayIndex, Instant createdAt, UUID coachId) {
		jdbc.update("INSERT INTO workout (id, coach_id, name, workout_plan_id, day_index, created_at)"
				+ " VALUES (?, ?, ?, ?::uuid, ?, ?)", id, coachId, name, planId, dayIndex,
				java.sql.Timestamp.from(createdAt));
		UUID exercise = UUID.randomUUID();
		jdbc.update("INSERT INTO workout_exercise (id, workout_id, exercise_id, position, coach_notes)"
				+ " VALUES (?, ?, ?::uuid, 1, 'note')", exercise, id, BENCH);
		jdbc.update("INSERT INTO workout_set (workout_exercise_id, set_number, set_type, planned_reps)"
				+ " VALUES (?, 1, 'WORKING', 8)", exercise);
		return id;
	}

	@Test
	void createReturnsOneEmptyWeek() throws Exception {
		AppUser coach = coach("c@x.test");
		send(coach, HttpMethod.POST, BASE, "{\"name\":\"  Push  \",\"description\":\"  \"}")
			.andExpect(status().isCreated())
			.andExpect(jsonPath("$.name").value("Push"))
			.andExpect(jsonPath("$.description").value(nullValue()))
			.andExpect(jsonPath("$.weeks").value(1))
			.andExpect(jsonPath("$.workouts", hasSize(0)))
			.andExpect(jsonPath("$.createdAt").isString())
			.andExpect(jsonPath("$.updatedAt").isString());
	}

	@Test
	void nameRequiredAndLength() throws Exception {
		AppUser coach = coach("c@x.test");
		send(coach, HttpMethod.POST, BASE, "{\"name\":\"  \"}").andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[0].field").value("name"))
			.andExpect(jsonPath("$.errors[0].code").value("REQUIRED"));
		send(coach, HttpMethod.POST, BASE, plan("a".repeat(121))).andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[0].field").value("name"))
			.andExpect(jsonPath("$.errors[0].code").value("TOO_LONG"));
		send(coach, HttpMethod.POST, BASE, "{\"name\":\"ok\",\"description\":\"" + "d".repeat(2001) + "\"}")
			.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[0].field").value("description"))
			.andExpect(jsonPath("$.errors[0].code").value("TOO_LONG"));
	}

	@Test
	void listSearchesAndSortsByLastEdited() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser other = coach("o@x.test");
		String oldest = create(coach, "Alpha Strength");
		create(coach, "Beta");
		create(coach, "Gamma strength");
		create(other, "Strength of other");
		addCopy(oldest, UUID.randomUUID(), "W1", 0, Instant.now(), coach.getId());
		addCopy(oldest, UUID.randomUUID(), "W2", 1, Instant.now(), coach.getId());
		send(coach, HttpMethod.PUT, BASE + "/" + oldest, "{\"name\":\"Alpha Strength\",\"description\":\"edited\"}")
			.andExpect(status().isOk());

		send(coach, HttpMethod.GET, BASE, null).andExpect(status().isOk())
			.andExpect(jsonPath("$.items", hasSize(3)))
			.andExpect(jsonPath("$.items[0].id").value(oldest))
			.andExpect(jsonPath("$.items[0].workoutCount").value(2))
			.andExpect(jsonPath("$.items[0].weeks").value(1))
			.andExpect(jsonPath("$.items[1].workoutCount").value(0))
			.andExpect(jsonPath("$.totalItems").value(3))
			.andExpect(jsonPath("$.totalPages").value(1));
		send(coach, HttpMethod.GET, BASE + "?q=STRENGTH", null).andExpect(status().isOk())
			.andExpect(jsonPath("$.items", hasSize(2)))
			.andExpect(jsonPath("$.items[0].id").value(oldest));
		send(coach, HttpMethod.GET, BASE + "?size=0", null).andExpect(status().isBadRequest());
	}

	@Test
	void getAndUpdate() throws Exception {
		AppUser coach = coach("c@x.test");
		String id = create(coach, "Old");
		String before = JsonPath.read(send(coach, HttpMethod.GET, BASE + "/" + id, null).andExpect(status().isOk())
			.andReturn().getResponse().getContentAsString(), "$.updatedAt");
		String after = JsonPath.read(send(coach, HttpMethod.PUT, BASE + "/" + id,
				"{\"name\":\"New\",\"description\":\"About\"}").andExpect(status().isOk())
			.andExpect(jsonPath("$.name").value("New"))
			.andExpect(jsonPath("$.description").value("About"))
			.andReturn().getResponse().getContentAsString(), "$.updatedAt");
		assertTrue(Instant.parse(after).isAfter(Instant.parse(before)));
		send(coach, HttpMethod.GET, BASE + "/" + id, null).andExpect(jsonPath("$.name").value("New"));
	}

	@Test
	void templateResponseHasNoClientFields() throws Exception {
		AppUser coach = coach("c@x.test");
		String id = create(coach, "T");
		addCopy(id, UUID.randomUUID(), "Day one", 0, Instant.parse("2026-01-01T00:00:00Z"), coach.getId());
		send(coach, HttpMethod.GET, BASE + "/" + id, null).andExpect(status().isOk())
			.andExpect(jsonPath("$.clientId").value(nullValue()))
			.andExpect(jsonPath("$.clientFirstName").value(nullValue()))
			.andExpect(jsonPath("$.startDate").value(nullValue()))
			.andExpect(jsonPath("$.endDate").value(nullValue()))
			.andExpect(jsonPath("$.status").value(nullValue()))
			.andExpect(jsonPath("$.sourceTemplateId").value(nullValue()))
			.andExpect(jsonPath("$.relationshipStatus").value(nullValue()))
			.andExpect(jsonPath("$.workouts[0].status").value("PLANNED"))
			.andExpect(jsonPath("$.workouts[0].scheduledDate").value(nullValue()));
	}

	@Test
	void otherCoachGets404() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser other = coach("o@x.test");
		String id = create(coach, "Mine");
		String path = BASE + "/" + id;
		send(other, HttpMethod.GET, path, null).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("WORKOUT_PLAN_NOT_FOUND"));
		send(other, HttpMethod.PUT, path, plan("X")).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("WORKOUT_PLAN_NOT_FOUND"));
		send(other, HttpMethod.DELETE, path, null).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("WORKOUT_PLAN_NOT_FOUND"));
		send(other, HttpMethod.POST, path + "/duplicate", null).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("WORKOUT_PLAN_NOT_FOUND"));
		send(coach, HttpMethod.GET, BASE + "/" + UNKNOWN, null).andExpect(status().isNotFound());
	}

	@Test
	void clientAndAnonymousRejected() throws Exception {
		AppUser client = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "cl@x.test");
		AppUser admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "ad@x.test");
		for (AppUser actor : List.of(client, admin)) {
			send(actor, HttpMethod.POST, BASE, plan("W")).andExpect(status().isForbidden());
			send(actor, HttpMethod.GET, BASE, null).andExpect(status().isForbidden());
			send(actor, HttpMethod.GET, BASE + "/" + UNKNOWN, null).andExpect(status().isForbidden());
		}
		send(null, HttpMethod.POST, BASE, plan("W")).andExpect(status().isUnauthorized());
		send(null, HttpMethod.GET, BASE, null).andExpect(status().isUnauthorized());
	}

	@Test
	void deleteRemovesPlanAndCopies() throws Exception {
		AppUser coach = coach("c@x.test");
		String id = create(coach, "P");
		addCopy(id, UUID.randomUUID(), "Copy", 0, Instant.now(), coach.getId());
		UUID library = UUID.randomUUID();
		jdbc.update("INSERT INTO workout (id, coach_id, name) VALUES (?, ?, 'Library')", library, coach.getId());

		send(coach, HttpMethod.DELETE, BASE + "/" + id, null).andExpect(status().isNoContent());

		assertEquals(0, jdbc.queryForObject("SELECT count(*) FROM workout_plan", Integer.class));
		assertEquals(0, jdbc.queryForObject("SELECT count(*) FROM workout WHERE workout_plan_id IS NOT NULL",
				Integer.class));
		assertEquals(1, jdbc.queryForObject("SELECT count(*) FROM workout WHERE id = ?", Integer.class, library));
		send(coach, HttpMethod.GET, BASE + "/" + id, null).andExpect(status().isNotFound());
	}

	@Test
	void duplicateCopiesEverythingInOrder() throws Exception {
		AppUser coach = coach("c@x.test");
		String id = create(coach, "X");
		jdbc.update("UPDATE workout_plan SET weeks = 2, description = 'desc' WHERE id = ?::uuid", id);
		Instant t = Instant.parse("2026-01-01T00:00:00Z");
		// ids and names deliberately do not sort in creation order
		UUID first = addCopy(id, UUID.fromString("ffffffff-0000-4000-8000-000000000001"), "Zeta", 0, t, coach.getId());
		UUID second = addCopy(id, UUID.fromString("00000000-0000-4000-8000-000000000002"), "Alpha", 0,
				t.plusNanos(1000), coach.getId());
		UUID third = addCopy(id, UUID.fromString("88888888-0000-4000-8000-000000000003"), "Mid", 0,
				t.plusNanos(2000), coach.getId());
		UUID later = addCopy(id, UUID.fromString("44444444-0000-4000-8000-000000000004"), "Week two", 8,
				t.plusNanos(3000), coach.getId());

		String body = send(coach, HttpMethod.POST, BASE + "/" + id + "/duplicate", null)
			.andExpect(status().isCreated())
			.andExpect(jsonPath("$.name").value("X (copy)"))
			.andExpect(jsonPath("$.description").value("desc"))
			.andExpect(jsonPath("$.weeks").value(2))
			.andExpect(jsonPath("$.workouts", hasSize(4)))
			.andExpect(jsonPath("$.workouts[0].name").value("Zeta"))
			.andExpect(jsonPath("$.workouts[1].name").value("Alpha"))
			.andExpect(jsonPath("$.workouts[2].name").value("Mid"))
			.andExpect(jsonPath("$.workouts[3].name").value("Week two"))
			.andExpect(jsonPath("$.workouts[0].dayIndex").value(0))
			.andExpect(jsonPath("$.workouts[3].dayIndex").value(8))
			.andExpect(jsonPath("$.workouts[0].exerciseCount").value(1))
			.andReturn().getResponse().getContentAsString();
		String copyId = JsonPath.read(body, "$.id");
		assertNotEquals(id, copyId);

		// a later read of the copy keeps the order, and the ids are all new
		send(coach, HttpMethod.GET, BASE + "/" + copyId, null)
			.andExpect(jsonPath("$.workouts[0].name").value("Zeta"))
			.andExpect(jsonPath("$.workouts[1].name").value("Alpha"))
			.andExpect(jsonPath("$.workouts[2].name").value("Mid"));
		Set<UUID> sourceIds = Set.of(first, second, third, later);
		List<UUID> copyWorkouts = jdbc.queryForList("SELECT id FROM workout WHERE workout_plan_id = ?::uuid",
				UUID.class, copyId);
		assertEquals(4, copyWorkouts.size());
		assertTrue(copyWorkouts.stream().noneMatch(sourceIds::contains));
		assertEquals(4, jdbc.queryForObject("""
				SELECT count(DISTINCT created_at) FROM workout WHERE workout_plan_id = ?::uuid
				""", Integer.class, copyId));
		Set<UUID> exerciseIds = new HashSet<>(jdbc.queryForList(
				"SELECT id FROM workout_exercise WHERE workout_id IN (SELECT id FROM workout WHERE workout_plan_id = ?::uuid)",
				UUID.class, copyId));
		assertEquals(4, exerciseIds.size());
		assertEquals(4, jdbc.queryForObject("""
				SELECT count(*) FROM workout_set s JOIN workout_exercise e ON e.id = s.workout_exercise_id
				JOIN workout w ON w.id = e.workout_id WHERE w.workout_plan_id = ?::uuid AND s.planned_reps = 8
				""", Integer.class, copyId));
		assertEquals(0, jdbc.queryForObject("""
				SELECT count(*) FROM workout_exercise WHERE id IN (
				  SELECT e.id FROM workout_exercise e JOIN workout w ON w.id = e.workout_id
				  WHERE w.workout_plan_id = ?::uuid) AND workout_id IN (?, ?, ?, ?)
				""", Integer.class, copyId, first, second, third, later));

		// editing the duplicate leaves the source alone
		send(coach, HttpMethod.PUT, BASE + "/" + copyId, plan("Renamed")).andExpect(status().isOk());
		send(coach, HttpMethod.GET, BASE + "/" + id, null).andExpect(jsonPath("$.name").value("X"))
			.andExpect(jsonPath("$.workouts", hasSize(4)));
	}

}
