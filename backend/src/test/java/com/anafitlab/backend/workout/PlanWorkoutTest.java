package com.anafitlab.backend.workout;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Duration;
import java.time.Instant;
import java.util.List;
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
import com.anafitlab.backend.support.MutableClock;
import com.anafitlab.backend.support.TestFixtures;
import com.jayway.jsonpath.JsonPath;

class PlanWorkoutTest extends IntegrationTestBase {

	private static final String BENCH = "e0000000-0000-4000-8000-000000000001";

	private static final String UNKNOWN = "11111111-1111-4111-8111-111111111111";

	private static final String PLANS = "/api/v1/coach/workout-plans";

	private static final String LIBRARY = "/api/v1/coach/workouts";

	@Autowired
	MockMvc mockMvc;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	JdbcTemplate jdbc;

	@Autowired
	MutableClock clock;

	private AppUser coach(String email) {
		return fixtures.user(Role.COACH, UserStatus.ACTIVE, email);
	}

	private ResultActions send(AppUser actor, HttpMethod method, String path, String json) throws Exception {
		// The test clock is frozen; each call moves it on so created_at orders workouts within a day.
		clock.advance(Duration.ofSeconds(1));
		MockHttpServletRequestBuilder request = MockMvcRequestBuilders.request(method, path);
		if (actor != null) {
			request.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor));
		}
		if (json != null) {
			request.contentType(MediaType.APPLICATION_JSON).content(json);
		}
		return mockMvc.perform(request);
	}

	private static String body(String name, int reps) {
		return "{\"name\":\"" + name + "\",\"exercises\":[{\"exerciseId\":\"" + BENCH
				+ "\",\"supersetGroup\":null,\"sets\":[{\"setType\":\"WORKING\",\"reps\":" + reps
				+ "},{\"setType\":\"WORKING\",\"reps\":" + reps + "}]}]}";
	}

	private String id(ResultActions result) throws Exception {
		return JsonPath.read(result.andReturn().getResponse().getContentAsString(), "$.id");
	}

	private String library(AppUser coach, String name) throws Exception {
		return id(send(coach, HttpMethod.POST, LIBRARY, body(name, 10)).andExpect(status().isCreated()));
	}

	private String plan(AppUser coach, String name) throws Exception {
		return id(send(coach, HttpMethod.POST, PLANS, "{\"name\":\"" + name + "\"}").andExpect(status().isCreated()));
	}

	private static String add(String libraryId, int day) {
		return "{\"libraryWorkoutId\":\"" + libraryId + "\",\"dayIndex\":" + day + "}";
	}

	private static String day(int day) {
		return "{\"dayIndex\":" + day + "}";
	}

	private String addTo(AppUser coach, String plan, String libraryId, int day) throws Exception {
		String response = send(coach, HttpMethod.POST, PLANS + "/" + plan + "/workouts", add(libraryId, day))
			.andExpect(status().isCreated()).andReturn().getResponse().getContentAsString();
		List<String> ids = JsonPath.read(response, "$.workouts[?(@.dayIndex==" + day + ")].id");
		return ids.get(ids.size() - 1);
	}

	private List<String> order(AppUser coach, String plan) throws Exception {
		String response = send(coach, HttpMethod.GET, PLANS + "/" + plan, null).andExpect(status().isOk()).andReturn()
			.getResponse().getContentAsString();
		return JsonPath.read(response, "$.workouts[*].name");
	}

	private Instant updatedAt(AppUser coach, String plan) throws Exception {
		String response = send(coach, HttpMethod.GET, PLANS + "/" + plan, null).andReturn().getResponse()
			.getContentAsString();
		return Instant.parse(JsonPath.read(response, "$.updatedAt"));
	}

	@Test
	void addCopiesTheLibraryWorkout() throws Exception {
		AppUser coach = coach("c@x.test");
		String lib = library(coach, "Push");
		String plan = plan(coach, "P");
		String response = send(coach, HttpMethod.POST, PLANS + "/" + plan + "/workouts", add(lib, 3))
			.andExpect(status().isCreated())
			.andExpect(jsonPath("$.workouts", hasSize(1)))
			.andExpect(jsonPath("$.workouts[0].name").value("Push"))
			.andExpect(jsonPath("$.workouts[0].dayIndex").value(3))
			.andExpect(jsonPath("$.workouts[0].exerciseCount").value(1))
			.andReturn().getResponse().getContentAsString();
		String copy = JsonPath.read(response, "$.workouts[0].id");
		assertTrue(!copy.equals(lib));
		send(coach, HttpMethod.GET, PLANS + "/" + plan + "/workouts/" + copy, null).andExpect(status().isOk())
			.andExpect(jsonPath("$.planId").value(plan))
			.andExpect(jsonPath("$.planName").value("P"))
			.andExpect(jsonPath("$.dayIndex").value(3))
			.andExpect(jsonPath("$.exercises", hasSize(1)))
			.andExpect(jsonPath("$.exercises[0].sets", hasSize(2)))
			.andExpect(jsonPath("$.createdAt").isString());
	}

	@Test
	void copySurvivesLibraryEditAndDelete() throws Exception {
		AppUser coach = coach("c@x.test");
		String lib = library(coach, "Push");
		String other = library(coach, "Pull");
		String plan = plan(coach, "P");
		String copy = addTo(coach, plan, lib, 0);
		String otherCopy = addTo(coach, plan, other, 1);
		send(coach, HttpMethod.PUT, LIBRARY + "/" + lib, body("Renamed", 5)).andExpect(status().isOk());
		send(coach, HttpMethod.DELETE, LIBRARY + "/" + lib, null).andExpect(status().isNoContent());
		send(coach, HttpMethod.GET, PLANS + "/" + plan + "/workouts/" + copy, null).andExpect(status().isOk())
			.andExpect(jsonPath("$.name").value("Push"))
			.andExpect(jsonPath("$.exercises[0].sets[0].reps").value(10));

		send(coach, HttpMethod.PUT, PLANS + "/" + plan + "/workouts/" + otherCopy, body("Changed", 3))
			.andExpect(status().isOk());
		send(coach, HttpMethod.GET, LIBRARY + "/" + other, null).andExpect(status().isOk())
			.andExpect(jsonPath("$.name").value("Pull"))
			.andExpect(jsonPath("$.exercises[0].sets[0].reps").value(10));
	}

	@Test
	void addValidation() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser other = coach("o@x.test");
		String plan = plan(coach, "P");
		String lib = library(coach, "Push");
		String path = PLANS + "/" + plan + "/workouts";
		send(coach, HttpMethod.POST, path, "{\"libraryWorkoutId\":\"" + lib + "\"}").andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[0].field").value("dayIndex"))
			.andExpect(jsonPath("$.errors[0].code").value("REQUIRED"));
		send(coach, HttpMethod.POST, path, "{\"dayIndex\":1}").andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[0].field").value("libraryWorkoutId"))
			.andExpect(jsonPath("$.errors[0].code").value("REQUIRED"));

		String foreign = library(other, "Foreign");
		send(coach, HttpMethod.POST, path, add(foreign, 0)).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("WORKOUT_NOT_FOUND"));
		send(coach, HttpMethod.POST, path, add(UNKNOWN, 0)).andExpect(status().isNotFound());
		String copy = addTo(coach, plan, lib, 0);
		send(coach, HttpMethod.POST, path, add(copy, 0)).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("WORKOUT_NOT_FOUND"));
		UUID booking = UUID.randomUUID();
		AppUser client = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "cl@x.test");
		jdbc.update("INSERT INTO workout (id, coach_id, client_id, name, scheduled_date) VALUES (?, ?, ?, 'B',"
				+ " CURRENT_DATE)", booking, coach.getId(), client.getId());
		send(coach, HttpMethod.POST, path, add(booking.toString(), 0)).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("WORKOUT_NOT_FOUND"));
	}

	@Test
	void dayIndexBeyondWeeksIsOutOfRange() throws Exception {
		AppUser coach = coach("c@x.test");
		String plan = plan(coach, "P");
		String lib = library(coach, "Push");
		String path = PLANS + "/" + plan + "/workouts";
		for (int bad : new int[] { 7, -1 }) {
			send(coach, HttpMethod.POST, path, add(lib, bad)).andExpect(status().isBadRequest())
				.andExpect(jsonPath("$.errors[0].field").value("dayIndex"))
				.andExpect(jsonPath("$.errors[0].code").value("OUT_OF_RANGE"));
		}
		String copy = addTo(coach, plan, lib, 6);
		send(coach, HttpMethod.POST, path + "/" + copy + "/move", day(7)).andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[0].code").value("OUT_OF_RANGE"));
		send(coach, HttpMethod.POST, path + "/" + copy + "/move", day(-1)).andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[0].code").value("OUT_OF_RANGE"));
	}

	@Test
	void sixthWorkoutInADayIsRejected() throws Exception {
		AppUser coach = coach("c@x.test");
		String plan = plan(coach, "P");
		String lib = library(coach, "Push");
		String path = PLANS + "/" + plan + "/workouts";
		for (int i = 0; i < 5; i++) {
			addTo(coach, plan, lib, 2);
		}
		send(coach, HttpMethod.POST, path, add(lib, 2)).andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("PLAN_DAY_FULL"));
		String sixth = addTo(coach, plan, lib, 3);
		send(coach, HttpMethod.POST, path + "/" + sixth + "/move", day(2)).andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("PLAN_DAY_FULL"));
	}

	@Test
	void moveGoesLastAndSameDayIsNoOp() throws Exception {
		AppUser coach = coach("c@x.test");
		String plan = plan(coach, "P");
		String a = addTo(coach, plan, library(coach, "A"), 0);
		addTo(coach, plan, library(coach, "B"), 0);
		String c = addTo(coach, plan, library(coach, "C"), 1);
		assertEquals(List.of("A", "B", "C"), order(coach, plan));
		send(coach, HttpMethod.POST, PLANS + "/" + plan + "/workouts/" + c + "/move", day(0))
			.andExpect(status().isOk())
			.andExpect(jsonPath("$.workouts[?(@.name=='C')].dayIndex").value(0));
		assertEquals(List.of("A", "B", "C"), order(coach, plan));
		send(coach, HttpMethod.POST, PLANS + "/" + plan + "/workouts/" + a + "/move", day(0))
			.andExpect(status().isOk());
		assertEquals(List.of("A", "B", "C"), order(coach, plan));
		// A moves away and back: it must now be last, which only holds if created_at was written.
		send(coach, HttpMethod.POST, PLANS + "/" + plan + "/workouts/" + a + "/move", day(1)).andExpect(status().isOk());
		send(coach, HttpMethod.POST, PLANS + "/" + plan + "/workouts/" + a + "/move", day(0)).andExpect(status().isOk());
		assertEquals(List.of("B", "C", "A"), order(coach, plan));
	}

	@Test
	void updateSavesOnlyTheCopy() throws Exception {
		AppUser coach = coach("c@x.test");
		String plan = plan(coach, "P");
		String lib = library(coach, "Push");
		String copy = addTo(coach, plan, lib, 0);
		String path = PLANS + "/" + plan + "/workouts/" + copy;
		send(coach, HttpMethod.PUT, path, body("Edited", 7)).andExpect(status().isOk())
			.andExpect(jsonPath("$.name").value("Edited"))
			.andExpect(jsonPath("$.planName").value("P"))
			.andExpect(jsonPath("$.dayIndex").value(0))
			.andExpect(jsonPath("$.exercises[0].sets[0].reps").value(7));
		send(coach, HttpMethod.GET, LIBRARY + "/" + lib, null).andExpect(jsonPath("$.name").value("Push"));
		send(coach, HttpMethod.PUT, path, body("Bad", 0)).andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[?(@.field=='exercises[0].sets[0].reps')].code").value("OUT_OF_RANGE"));
	}

	@Test
	void completedCopyCannotBeEditedMovedOrRemoved() throws Exception {
		AppUser coach = coach("c@x.test");
		String plan = plan(coach, "P");
		String copy = addTo(coach, plan, library(coach, "Push"), 0);
		jdbc.update("UPDATE workout SET status = 'COMPLETED', started_at = now(), completed_at = now() WHERE id = ?::uuid", copy);
		String path = PLANS + "/" + plan + "/workouts/" + copy;
		send(coach, HttpMethod.PUT, path, body("X", 5)).andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("WORKOUT_NOT_PLANNED"));
		send(coach, HttpMethod.POST, path + "/move", day(1)).andExpect(status().isConflict());
		send(coach, HttpMethod.DELETE, path, null).andExpect(status().isConflict());
	}

	@Test
	void removeDeletesTheCopy() throws Exception {
		AppUser coach = coach("c@x.test");
		String plan = plan(coach, "P");
		String copy = addTo(coach, plan, library(coach, "Push"), 0);
		send(coach, HttpMethod.DELETE, PLANS + "/" + plan + "/workouts/" + copy, null).andExpect(status().isOk())
			.andExpect(jsonPath("$.workouts", hasSize(0)));
		send(coach, HttpMethod.GET, PLANS + "/" + plan + "/workouts/" + copy, null).andExpect(status().isNotFound());
		assertEquals(0, jdbc.queryForObject("SELECT count(*) FROM workout WHERE id = ?::uuid", Integer.class, copy));
	}

	@Test
	void planWorkoutIdsAreScopedToTheirPlan() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser other = coach("o@x.test");
		String planA = plan(coach, "A");
		String planB = plan(coach, "B");
		String copy = addTo(coach, planA, library(coach, "Push"), 0);
		String wrong = PLANS + "/" + planB + "/workouts/" + copy;
		send(coach, HttpMethod.GET, wrong, null).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("WORKOUT_NOT_FOUND"));
		send(coach, HttpMethod.PUT, wrong, body("X", 5)).andExpect(status().isNotFound());
		send(coach, HttpMethod.POST, wrong + "/move", day(1)).andExpect(status().isNotFound());
		send(coach, HttpMethod.DELETE, wrong, null).andExpect(status().isNotFound());

		String right = PLANS + "/" + planA + "/workouts/" + copy;
		send(other, HttpMethod.GET, right, null).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("WORKOUT_PLAN_NOT_FOUND"));
		send(other, HttpMethod.PUT, right, body("X", 5)).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("WORKOUT_PLAN_NOT_FOUND"));
		send(other, HttpMethod.POST, right + "/move", day(1)).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("WORKOUT_PLAN_NOT_FOUND"));
		send(other, HttpMethod.DELETE, right, null).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("WORKOUT_PLAN_NOT_FOUND"));
		send(other, HttpMethod.POST, PLANS + "/" + planA + "/workouts", add(library(other, "L"), 0))
			.andExpect(status().isNotFound()).andExpect(jsonPath("$.code").value("WORKOUT_PLAN_NOT_FOUND"));
	}

	@Test
	void actionsBumpPlanUpdatedAt() throws Exception {
		AppUser coach = coach("c@x.test");
		String plan = plan(coach, "P");
		String lib = library(coach, "Push");
		Instant before = updatedAt(coach, plan);
		String copy = addTo(coach, plan, lib, 0);
		Instant afterAdd = updatedAt(coach, plan);
		assertTrue(afterAdd.isAfter(before));
		String path = PLANS + "/" + plan + "/workouts/" + copy;
		send(coach, HttpMethod.POST, path + "/move", day(1)).andExpect(status().isOk());
		Instant afterMove = updatedAt(coach, plan);
		assertTrue(afterMove.isAfter(afterAdd));
		send(coach, HttpMethod.PUT, path, body("E", 4)).andExpect(status().isOk());
		Instant afterUpdate = updatedAt(coach, plan);
		assertTrue(afterUpdate.isAfter(afterMove));
		send(coach, HttpMethod.DELETE, path, null).andExpect(status().isOk());
		assertTrue(updatedAt(coach, plan).isAfter(afterUpdate));
	}

}
