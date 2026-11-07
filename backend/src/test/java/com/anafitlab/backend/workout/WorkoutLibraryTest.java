package com.anafitlab.backend.workout;

import static org.hamcrest.Matchers.containsInAnyOrder;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.nullValue;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Instant;
import java.util.ArrayList;
import java.util.List;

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
import com.anafitlab.backend.workout.entity.Exercise;
import com.anafitlab.backend.workout.entity.MuscleGroup;
import com.anafitlab.backend.workout.repository.ExerciseRepository;
import com.jayway.jsonpath.JsonPath;

class WorkoutLibraryTest extends IntegrationTestBase {

	private static final String BENCH = "e0000000-0000-4000-8000-000000000001";

	private static final String UNKNOWN = "11111111-1111-4111-8111-111111111111";

	private static final String BASE = "/api/v1/coach/workouts";

	@Autowired
	MockMvc mockMvc;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	ExerciseRepository exercises;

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

	private static String set(String type, int reps) {
		return "{\"setType\":\"" + type + "\",\"reps\":" + reps + "}";
	}

	private static String ex(String exerciseId, String group, String... sets) {
		return "{\"exerciseId\":\"" + exerciseId + "\",\"supersetGroup\":" + group + ",\"sets\":["
				+ String.join(",", sets) + "]}";
	}

	private static String body(String name, String... exercises) {
		return "{\"name\":\"" + name + "\",\"exercises\":[" + String.join(",", exercises) + "]}";
	}

	private static String simple(String name) {
		return body(name, ex(BENCH, "null", set("WORKING", 10)));
	}

	private String create(AppUser actor, String json) throws Exception {
		String response = send(actor, HttpMethod.POST, BASE, json).andExpect(status().isCreated()).andReturn()
			.getResponse().getContentAsString();
		return JsonPath.read(response, "$.id");
	}

	private Exercise own(AppUser owner, String name) {
		Exercise e = new Exercise();
		e.setOwnerId(owner.getId());
		e.setName(name);
		e.setPrimaryMuscleGroup(MuscleGroup.CHEST);
		return exercises.save(e);
	}

	@Test
	void createAndDuplicateReturnTimestamps() throws Exception {
		AppUser coach = coach("c@x.test");
		String created = send(coach, HttpMethod.POST, BASE, simple("W")).andExpect(status().isCreated())
			.andExpect(jsonPath("$.createdAt").isString())
			.andExpect(jsonPath("$.updatedAt").isString())
			.andReturn().getResponse().getContentAsString();
		String id = JsonPath.read(created, "$.id");
		send(coach, HttpMethod.POST, BASE + "/" + id + "/duplicate", null).andExpect(status().isCreated())
			.andExpect(jsonPath("$.createdAt").isString())
			.andExpect(jsonPath("$.updatedAt").isString());
	}

	@Test
	void tooManyExercisesIsRejectedBeforeTheLookup() throws Exception {
		AppUser coach = coach("c@x.test");
		List<String> many = new ArrayList<>();
		for (int i = 0; i < 31; i++) {
			many.add(ex(java.util.UUID.randomUUID().toString(), "null", set("WORKING", 5)));
		}
		String json = body("W", many.toArray(String[]::new));
		send(coach, HttpMethod.POST, BASE, json).andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors", hasSize(1)))
			.andExpect(jsonPath("$.errors[0].field").value("exercises"))
			.andExpect(jsonPath("$.errors[0].code").value("TOO_MANY"));
		String id = create(coach, simple("W"));
		send(coach, HttpMethod.PUT, BASE + "/" + id, json).andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors", hasSize(1)))
			.andExpect(jsonPath("$.errors[0].field").value("exercises"))
			.andExpect(jsonPath("$.errors[0].code").value("TOO_MANY"));
	}

	@Test
	void concurrentSavesOfTheSameWorkoutNeverFail() throws Exception {
		AppUser coach = coach("c@x.test");
		String id = create(coach, simple("W"));
		java.util.concurrent.ExecutorService pool = java.util.concurrent.Executors.newFixedThreadPool(6);
		try {
			List<java.util.concurrent.Future<Integer>> results = new ArrayList<>();
			for (int i = 0; i < 6; i++) {
				String json = body("W" + i, ex(BENCH, "null", set("WORKING", 5 + i), set("WORKING", 6)));
				results.add(pool.submit(() -> send(coach, HttpMethod.PUT, BASE + "/" + id, json).andReturn()
					.getResponse().getStatus()));
			}
			for (java.util.concurrent.Future<Integer> r : results) {
				assertEquals(200, r.get());
			}
		}
		finally {
			pool.shutdownNow();
		}
	}

	@Test
	void createReturns201AndGetReturnsSameContent() throws Exception {
		AppUser coach = coach("c@x.test");
		String json = body("Push A", ex(BENCH, "null", set("WORKING", 8)),
				"{\"exerciseId\":\"" + BENCH + "\",\"supersetGroup\":4,\"restSeconds\":90,\"coachNotes\":\"slow\","
						+ "\"sets\":[{\"setType\":\"WORKING\",\"reps\":12,\"weightKg\":60.5,\"rpe\":7.5},"
						+ set("DROP", 10) + "]}");
		json = json.replace("\"supersetGroup\":null", "\"supersetGroup\":4");
		String id = create(coach, json);
		for (ResultActions r : List.of(send(coach, HttpMethod.GET, BASE + "/" + id, null))) {
			r.andExpect(status().isOk())
				.andExpect(jsonPath("$.id").value(id))
				.andExpect(jsonPath("$.name").value("Push A"))
				.andExpect(jsonPath("$.exercises", hasSize(2)))
				.andExpect(jsonPath("$.exercises[0].supersetGroup").value(1))
				.andExpect(jsonPath("$.exercises[1].supersetGroup").value(1))
				.andExpect(jsonPath("$.exercises[0].name").value("Barbell Bench Press"))
				.andExpect(jsonPath("$.exercises[0].scope").value("GLOBAL"))
				.andExpect(jsonPath("$.exercises[0].deleted").value(false))
				.andExpect(jsonPath("$.exercises[1].restSeconds").value(90))
				.andExpect(jsonPath("$.exercises[1].coachNotes").value("slow"))
				.andExpect(jsonPath("$.exercises[1].sets", hasSize(2)))
				.andExpect(jsonPath("$.exercises[1].sets[0].reps").value(12))
				.andExpect(jsonPath("$.exercises[1].sets[0].weightKg").value(60.5))
				.andExpect(jsonPath("$.exercises[1].sets[0].rpe").value(7.5))
				.andExpect(jsonPath("$.exercises[1].sets[1].reps").value(10))
				.andExpect(jsonPath("$.exercises[1].sets[1].setType").value("DROP"));
		}
	}

	@Test
	void updateReplacesEverything() throws Exception {
		AppUser coach = coach("c@x.test");
		String id = create(coach, body("W", ex(BENCH, "null", set("WORKING", 5), set("WORKING", 5)),
				ex(BENCH, "null", set("WORKING", 5)), ex(BENCH, "null", set("WORKING", 5))));
		send(coach, HttpMethod.PUT, BASE + "/" + id, body("W2", ex(BENCH, "null", set("WORKING", 6))))
			.andExpect(status().isOk())
			.andExpect(jsonPath("$.name").value("W2"))
			.andExpect(jsonPath("$.exercises", hasSize(1)));
		send(coach, HttpMethod.GET, BASE + "/" + id, null).andExpect(jsonPath("$.exercises", hasSize(1)));
		assertEquals(1, jdbc.queryForObject("SELECT count(*) FROM workout_exercise", Integer.class));
		assertEquals(1, jdbc.queryForObject("SELECT count(*) FROM workout_set", Integer.class));
	}

	@Test
	void updateMovesUpdatedAtEvenWhenOnlyChildrenChange() throws Exception {
		AppUser coach = coach("c@x.test");
		String id = create(coach, simple("W"));
		Instant before = jdbc.queryForObject("SELECT updated_at FROM workout", java.sql.Timestamp.class).toInstant();
		String put = send(coach, HttpMethod.PUT, BASE + "/" + id, body("W", ex(BENCH, "null", set("WORKING", 11))))
			.andExpect(status().isOk()).andReturn().getResponse().getContentAsString();
		String got = send(coach, HttpMethod.GET, BASE + "/" + id, null).andReturn().getResponse().getContentAsString();
		Instant after = jdbc.queryForObject("SELECT updated_at FROM workout", java.sql.Timestamp.class).toInstant();
		assertTrue(after.isAfter(before));
		Instant putUpdated = Instant.parse(JsonPath.read(put, "$.updatedAt"));
		assertEquals(Instant.parse(JsonPath.read(got, "$.updatedAt")), putUpdated);
		assertEquals(after, putUpdated);
		Instant created = Instant.parse(JsonPath.read(put, "$.createdAt"));
		assertEquals(Instant.parse(JsonPath.read(got, "$.createdAt")), created);
		assertTrue(!putUpdated.isBefore(created));
	}

	@Test
	void duplicateKeepsDeletedExercise() throws Exception {
		AppUser coach = coach("c@x.test");
		Exercise mine = own(coach, "Mine");
		String id = create(coach, body("W", ex(mine.getId().toString(), "null", set("WORKING", 5))));
		mine.setDeletedAt(Instant.now());
		exercises.save(mine);
		send(coach, HttpMethod.POST, BASE + "/" + id + "/duplicate", null).andExpect(status().isCreated())
			.andExpect(jsonPath("$.exercises[0].exerciseId").value(mine.getId().toString()))
			.andExpect(jsonPath("$.exercises[0].deleted").value(true));
	}

	@Test
	void duplicateCopiesUnderCopyName() throws Exception {
		AppUser coach = coach("c@x.test");
		String id = create(coach, simple("Push A"));
		String response = send(coach, HttpMethod.POST, BASE + "/" + id + "/duplicate", null)
			.andExpect(status().isCreated())
			.andExpect(jsonPath("$.name").value("Push A (copy)"))
			.andExpect(jsonPath("$.exercises", hasSize(1)))
			.andReturn().getResponse().getContentAsString();
		String copyId = JsonPath.read(response, "$.id");
		send(coach, HttpMethod.PUT, BASE + "/" + copyId, simple("Changed")).andExpect(status().isOk());
		send(coach, HttpMethod.GET, BASE + "/" + id, null).andExpect(jsonPath("$.name").value("Push A"));
	}

	@Test
	void deleteRemovesWorkout() throws Exception {
		AppUser coach = coach("c@x.test");
		String id = create(coach, simple("W"));
		send(coach, HttpMethod.DELETE, BASE + "/" + id, null).andExpect(status().isNoContent());
		send(coach, HttpMethod.GET, BASE + "/" + id, null).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("WORKOUT_NOT_FOUND"));
		assertEquals(0, jdbc.queryForObject("SELECT count(*) FROM workout_set", Integer.class));
	}

	@Test
	void otherCoachGets404() throws Exception {
		AppUser owner = coach("o@x.test");
		AppUser other = coach("x@x.test");
		String id = create(owner, simple("W"));
		send(other, HttpMethod.GET, BASE + "/" + id, null).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("WORKOUT_NOT_FOUND"));
		send(other, HttpMethod.PUT, BASE + "/" + id, simple("Z")).andExpect(status().isNotFound());
		send(other, HttpMethod.DELETE, BASE + "/" + id, null).andExpect(status().isNotFound());
		send(other, HttpMethod.POST, BASE + "/" + id + "/duplicate", null).andExpect(status().isNotFound());
	}

	@Test
	void clientAndAdminGet403() throws Exception {
		AppUser client = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "cl@x.test");
		AppUser admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "ad@x.test");
		for (AppUser actor : List.of(client, admin)) {
			send(actor, HttpMethod.POST, BASE, simple("W")).andExpect(status().isForbidden());
			send(actor, HttpMethod.GET, BASE + "/" + UNKNOWN, null).andExpect(status().isForbidden());
		}
	}

	@Test
	void anonymousGets401() throws Exception {
		send(null, HttpMethod.POST, BASE, simple("W")).andExpect(status().isUnauthorized());
		send(null, HttpMethod.GET, BASE + "/" + UNKNOWN, null).andExpect(status().isUnauthorized());
	}

	@Test
	void fieldErrorsUseFullPaths() throws Exception {
		AppUser coach = coach("c@x.test");
		String json = "{\"name\":\" \",\"exercises\":[" + ex(BENCH, "null", set("WORKING", 5)) + ","
				+ ex(BENCH, "null", set("WORKING", 0)) + ",{\"exerciseId\":\"" + BENCH
				+ "\",\"restSeconds\":601,\"sets\":[{\"setType\":null,\"reps\":5,\"weightKg\":1000.01}]}]}";
		send(coach, HttpMethod.POST, BASE, json).andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors", hasSize(5)))
			.andExpect(jsonPath("$.errors[?(@.field=='name')].code").value(containsInAnyOrder("REQUIRED")))
			.andExpect(jsonPath("$.errors[?(@.field=='exercises[1].sets[0].reps')].code")
				.value(containsInAnyOrder("OUT_OF_RANGE")))
			.andExpect(jsonPath("$.errors[?(@.field=='exercises[2].sets[0].weightKg')].code")
				.value(containsInAnyOrder("OUT_OF_RANGE")))
			.andExpect(jsonPath("$.errors[?(@.field=='exercises[2].restSeconds')].code")
				.value(containsInAnyOrder("OUT_OF_RANGE")))
			.andExpect(jsonPath("$.errors[?(@.field=='exercises[2].sets[0].setType')].code")
				.value(containsInAnyOrder("REQUIRED")));
	}

	@Test
	void badFieldOnMissingWorkoutIs400() throws Exception {
		AppUser coach = coach("c@x.test");
		send(coach, HttpMethod.PUT, BASE + "/" + UNKNOWN, "{\"name\":\"\",\"exercises\":[]}")
			.andExpect(status().isBadRequest());
	}

	@Test
	void limits() throws Exception {
		AppUser coach = coach("c@x.test");
		send(coach, HttpMethod.POST, BASE, body("W")).andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[0].field").value("exercises"))
			.andExpect(jsonPath("$.errors[0].code").value("REQUIRED"));
		List<String> many = new ArrayList<>();
		for (int i = 0; i < 31; i++) {
			many.add(ex(BENCH, "null", set("WORKING", 5)));
		}
		send(coach, HttpMethod.POST, BASE, body("W", many.toArray(String[]::new))).andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[0].field").value("exercises"))
			.andExpect(jsonPath("$.errors[0].code").value("TOO_MANY"));
		String[] sets = new String[21];
		java.util.Arrays.fill(sets, set("WORKING", 5));
		send(coach, HttpMethod.POST, BASE, body("W", ex(BENCH, "null", sets))).andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[0].field").value("exercises[0].sets"))
			.andExpect(jsonPath("$.errors[0].code").value("TOO_MANY"));
	}

	@Test
	void otherCoachesExerciseNotAvailable() throws Exception {
		AppUser coach = coach("c@x.test");
		Exercise foreign = own(coach("o@x.test"), "Foreign");
		send(coach, HttpMethod.POST, BASE, body("W", ex(foreign.getId().toString(), "null", set("WORKING", 5))))
			.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[0].field").value("exercises[0].exerciseId"))
			.andExpect(jsonPath("$.errors[0].code").value("EXERCISE_NOT_AVAILABLE"));
	}

	@Test
	void unknownExerciseNotAvailable() throws Exception {
		AppUser coach = coach("c@x.test");
		send(coach, HttpMethod.POST, BASE, body("W", ex(UNKNOWN, "null", set("WORKING", 5))))
			.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[0].field").value("exercises[0].exerciseId"))
			.andExpect(jsonPath("$.errors[0].code").value("EXERCISE_NOT_AVAILABLE"));
	}

	@Test
	void deletedExerciseKeptOnResave() throws Exception {
		AppUser coach = coach("c@x.test");
		Exercise mine = own(coach, "Mine");
		String mineId = mine.getId().toString();
		String id = create(coach, body("W", ex(mineId, "null", set("WORKING", 5))));
		mine.setDeletedAt(Instant.now());
		exercises.save(mine);
		send(coach, HttpMethod.PUT, BASE + "/" + id,
				body("W", ex(mineId, "null", set("WORKING", 6)), ex(BENCH, "null", set("WORKING", 6))))
			.andExpect(status().isOk())
			.andExpect(jsonPath("$.exercises[0].exerciseId").value(mineId))
			.andExpect(jsonPath("$.exercises[0].deleted").value(true))
			.andExpect(jsonPath("$.exercises[1].deleted").value(false));
		send(coach, HttpMethod.GET, BASE + "/" + id, null).andExpect(jsonPath("$.exercises[0].deleted").value(true));
	}

	@Test
	void deletedExerciseRejectedInOtherWorkout() throws Exception {
		AppUser coach = coach("c@x.test");
		Exercise mine = own(coach, "Mine");
		String mineId = mine.getId().toString();
		String other = create(coach, simple("Other"));
		mine.setDeletedAt(Instant.now());
		exercises.save(mine);
		send(coach, HttpMethod.PUT, BASE + "/" + other, body("Other", ex(mineId, "null", set("WORKING", 5))))
			.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[0].code").value("EXERCISE_NOT_AVAILABLE"));
		send(coach, HttpMethod.POST, BASE, body("New", ex(mineId, "null", set("WORKING", 5))))
			.andExpect(status().isBadRequest());
	}

	@Test
	void sameExerciseTwiceIsAllowed() throws Exception {
		AppUser coach = coach("c@x.test");
		String id = create(coach, body("W", ex(BENCH, "null", set("WARMUP", 10)), ex(BENCH, "null", set("WORKING", 5))));
		send(coach, HttpMethod.GET, BASE + "/" + id, null).andExpect(jsonPath("$.exercises", hasSize(2)))
			.andExpect(jsonPath("$.exercises[0].sets[0].setType").value("WARMUP"))
			.andExpect(jsonPath("$.exercises[1].sets[0].setType").value("WORKING"));
		String other = create(coach, simple("Other"));
		send(coach, HttpMethod.PUT, BASE + "/" + other, body("Other", ex(BENCH, "null", set("WORKING", 5)),
				ex(BENCH, "null", set("WORKING", 6)))).andExpect(status().isOk());
		send(coach, HttpMethod.GET, BASE + "/" + other, null).andExpect(jsonPath("$.exercises", hasSize(2)))
			.andExpect(jsonPath("$.exercises[1].sets[0].reps").value(6));
	}

	@Test
	void supersetOfOneIsInvalid() throws Exception {
		AppUser coach = coach("c@x.test");
		send(coach, HttpMethod.POST, BASE, body("W", ex(BENCH, "1", set("WORKING", 5)), ex(BENCH, "null", set("WORKING", 5))))
			.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[0].field").value("exercises[0].supersetGroup"))
			.andExpect(jsonPath("$.errors[0].code").value("SUPERSET_INVALID"));
	}

	@Test
	void supersetWithGapIsInvalid() throws Exception {
		AppUser coach = coach("c@x.test");
		send(coach, HttpMethod.POST, BASE, body("W", ex(BENCH, "1", set("WORKING", 5)),
				ex(BENCH, "null", set("WORKING", 5)), ex(BENCH, "1", set("WORKING", 5))))
			.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[*].code", containsInAnyOrder("SUPERSET_INVALID", "SUPERSET_INVALID")));
	}

	@Test
	void pendingCoachMayUseTheLibrary() throws Exception {
		AppUser pending = fixtures.user(Role.COACH, UserStatus.PENDING, "p@x.test");
		String id = create(pending, simple("W"));
		send(pending, HttpMethod.GET, BASE + "/" + id, null).andExpect(status().isOk());
	}

	@Test
	void descriptionAndNotesAreTrimmedAndBlankBecomesNull() throws Exception {
		AppUser coach = coach("c@x.test");
		String json = "{\"name\":\"  W  \",\"description\":\"  hi  \",\"exercises\":[{\"exerciseId\":\"" + BENCH
				+ "\",\"coachNotes\":\"   \",\"sets\":[" + set("WORKING", 5) + "]}]}";
		String id = create(coach, json);
		send(coach, HttpMethod.GET, BASE + "/" + id, null).andExpect(jsonPath("$.name").value("W"))
			.andExpect(jsonPath("$.description").value("hi"))
			.andExpect(jsonPath("$.exercises[0].coachNotes").value(nullValue()))
			.andExpect(jsonPath("$.exercises[0].sets[0].weightKg").value(nullValue()))
			.andExpect(jsonPath("$.exercises[0].supersetGroup").value(nullValue()));
		String blankDesc = "{\"name\":\"W\",\"description\":\"  \",\"exercises\":[" + ex(BENCH, "null", set("WORKING", 5))
				+ "]}";
		String id2 = create(coach, blankDesc);
		send(coach, HttpMethod.GET, BASE + "/" + id2, null).andExpect(jsonPath("$.description").value(nullValue()));
	}

	private ResultActions list(AppUser actor, String... params) throws Exception {
		MockHttpServletRequestBuilder request = MockMvcRequestBuilders.get(BASE).header(HttpHeaders.AUTHORIZATION,
				fixtures.bearer(actor));
		for (int i = 0; i < params.length; i += 2) {
			request.param(params[i], params[i + 1]);
		}
		return mockMvc.perform(request);
	}

	@Test
	void listShowsOnlyMineOrderedByName() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser other = coach("o@x.test");
		create(coach, simple("b"));
		create(coach, simple("A"));
		create(coach, simple("c"));
		create(other, simple("Theirs"));
		list(coach).andExpect(status().isOk())
			.andExpect(jsonPath("$.items[*].name").value(org.hamcrest.Matchers.contains("A", "b", "c")))
			.andExpect(jsonPath("$.items[0].updatedAt").exists())
			.andExpect(jsonPath("$.page").value(0))
			.andExpect(jsonPath("$.size").value(20))
			.andExpect(jsonPath("$.totalItems").value(3))
			.andExpect(jsonPath("$.totalPages").value(1));
	}

	@Test
	void listSearchIsCaseInsensitiveAndEscapesWildcards() throws Exception {
		AppUser coach = coach("c@x.test");
		create(coach, simple("Push A"));
		create(coach, simple("Legs"));
		create(coach, simple("100% effort"));
		list(coach, "q", "PUSH").andExpect(jsonPath("$.items", hasSize(1)))
			.andExpect(jsonPath("$.items[0].name").value("Push A"));
		list(coach, "q", "%").andExpect(jsonPath("$.items", hasSize(1)))
			.andExpect(jsonPath("$.items[0].name").value("100% effort"))
			.andExpect(jsonPath("$.totalItems").value(1));
	}

	@Test
	void listPaginates() throws Exception {
		AppUser coach = coach("c@x.test");
		for (String n : List.of("a", "b", "c", "d", "e")) {
			create(coach, simple(n));
		}
		list(coach, "size", "2", "page", "1").andExpect(status().isOk())
			.andExpect(jsonPath("$.items[*].name").value(org.hamcrest.Matchers.contains("c", "d")))
			.andExpect(jsonPath("$.page").value(1))
			.andExpect(jsonPath("$.size").value(2))
			.andExpect(jsonPath("$.totalItems").value(5))
			.andExpect(jsonPath("$.totalPages").value(3));
	}

	@Test
	void listCountsExercises() throws Exception {
		AppUser coach = coach("c@x.test");
		create(coach, body("Three", ex(BENCH, "null", set("WORKING", 5)), ex(BENCH, "null", set("WORKING", 5)),
				ex(BENCH, "null", set("WORKING", 5))));
		create(coach, simple("One"));
		list(coach).andExpect(jsonPath("$.items[0].name").value("One"))
			.andExpect(jsonPath("$.items[0].exerciseCount").value(1))
			.andExpect(jsonPath("$.items[1].exerciseCount").value(3));
	}

	@Test
	void listQueryTooLongIs400() throws Exception {
		AppUser coach = coach("c@x.test");
		list(coach, "q", "x".repeat(101)).andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[0].code").value("TOO_LONG"));
		list(coach, "size", "0").andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[0].code").value("MIN"));
	}

	@Test
	void bookingsAreNotInTheLibrary() throws Exception {
		AppUser coach = coach("coach@x.ro");
		AppUser client = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "client@x.ro");
		fixtures.link(coach, client, com.anafitlab.backend.client.entity.RelationshipStatus.ACTIVE);
		send(coach, HttpMethod.POST, BASE, body("Library", ex(BENCH, "null", set("WORKING", 10)))).andExpect(status().isCreated());
		java.util.UUID booking = java.util.UUID.randomUUID();
		jdbc.update("""
				INSERT INTO workout (id, coach_id, name, client_id, scheduled_date)
				VALUES (?, ?, 'Booked', ?, DATE '2026-11-02')
				""", booking, coach.getId(), client.getId());

		send(coach, HttpMethod.GET, BASE, null).andExpect(status().isOk())
			.andExpect(jsonPath("$.totalItems").value(1))
			.andExpect(jsonPath("$.items[0].name").value("Library"));
		String url = BASE + "/" + booking;
		for (ResultActions r : List.of(send(coach, HttpMethod.GET, url, null),
				send(coach, HttpMethod.PUT, url, body("X", ex(BENCH, "null", set("WORKING", 10)))),
				send(coach, HttpMethod.DELETE, url, null),
				send(coach, HttpMethod.POST, url + "/duplicate", null))) {
			r.andExpect(status().isNotFound()).andExpect(jsonPath("$.code").value("WORKOUT_NOT_FOUND"));
		}
	}

	@Test
	void libraryNeverSeesPlanCopies() throws Exception {
		AppUser coach = coach("coach@x.ro");
		java.util.UUID plan = java.util.UUID.randomUUID();
		java.util.UUID copy = java.util.UUID.randomUUID();
		jdbc.update("INSERT INTO workout_plan (id, coach_id, name) VALUES (?, ?, 'Plan')", plan, coach.getId());
		jdbc.update("INSERT INTO workout (id, coach_id, name, workout_plan_id, day_index) VALUES (?, ?, 'Copy', ?, 0)",
				copy, coach.getId(), plan);
		String path = BASE + "/" + copy;

		send(coach, HttpMethod.GET, BASE, null).andExpect(status().isOk()).andExpect(jsonPath("$.items", hasSize(0)));
		send(coach, HttpMethod.GET, path, null).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("WORKOUT_NOT_FOUND"));
		send(coach, HttpMethod.PUT, path, simple("Renamed")).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("WORKOUT_NOT_FOUND"));
		send(coach, HttpMethod.DELETE, path, null).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("WORKOUT_NOT_FOUND"));
		send(coach, HttpMethod.POST, path + "/duplicate", null).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("WORKOUT_NOT_FOUND"));
	}

}
