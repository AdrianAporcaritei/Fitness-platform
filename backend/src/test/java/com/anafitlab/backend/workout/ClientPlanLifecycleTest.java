package com.anafitlab.backend.workout;

import static org.hamcrest.Matchers.hasSize;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.atomic.AtomicReference;

import javax.sql.DataSource;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.mock.web.MockHttpServletResponse;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.MutableClock;
import com.anafitlab.backend.support.RowLockRace;
import com.anafitlab.backend.support.TestFixtures;
import com.jayway.jsonpath.JsonPath;

/** End, change start and delete of client plans. */
class ClientPlanLifecycleTest extends IntegrationTestBase {

	private static final String BENCH = "e0000000-0000-4000-8000-000000000001";

	private static final String PLANS = "/api/v1/coach/workout-plans";

	private static final String LIBRARY = "/api/v1/coach/workouts";

	private static final String START = "2026-11-16";

	@Autowired
	MockMvc mockMvc;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	MutableClock clock;

	@Autowired
	JdbcTemplate jdbc;

	@Autowired
	DataSource dataSource;

	private AppUser coach;

	private AppUser client;

	private String template;

	private String lib;

	private ResultActions send(AppUser actor, HttpMethod method, String path, String json) throws Exception {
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
				+ "\",\"supersetGroup\":null,\"sets\":[{\"setType\":\"WORKING\",\"reps\":" + reps + "}]}]}";
	}

	private static String day(int dayIndex) {
		return "{\"dayIndex\":" + dayIndex + "}";
	}

	private static String addBody(String lib, int dayIndex) {
		return "{\"libraryWorkoutId\":\"" + lib + "\",\"dayIndex\":" + dayIndex + "}";
	}

	private static String json(ResultActions result) throws Exception {
		return result.andReturn().getResponse().getContentAsString();
	}

	private static String id(ResultActions result) throws Exception {
		return JsonPath.read(json(result), "$.id");
	}

	/**
	 * Coach, ACTIVE client, a library workout "A" and a template of {@code weeks} weeks holding a copy of
	 * "A" on each of {@code days}; returns the client plan assigned from {@link #START}.
	 */
	private String clientPlan(int weeks, int... days) throws Exception {
		coach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "c@x.test");
		client = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "k@x.test", "Ana", "Pop");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		lib = id(send(coach, HttpMethod.POST, LIBRARY, body("A", 10)).andExpect(status().isCreated()));
		template = id(send(coach, HttpMethod.POST, PLANS, "{\"name\":\"Plan\"}").andExpect(status().isCreated()));
		for (int i = 1; i < weeks; i++) {
			send(coach, HttpMethod.POST, PLANS + "/" + template + "/weeks", null).andExpect(status().isOk());
		}
		for (int d : days) {
			send(coach, HttpMethod.POST, PLANS + "/" + template + "/workouts", addBody(lib, d))
				.andExpect(status().isCreated());
		}
		return id(send(coach, HttpMethod.POST, PLANS + "/" + template + "/assign",
				"{\"clientId\":\"" + client.getId() + "\",\"startDate\":\"" + START + "\"}")
			.andExpect(status().isCreated()));
	}

	private String workoutOn(String plan, int dayIndex) throws Exception {
		List<String> ids = JsonPath.read(json(send(coach, HttpMethod.GET, PLANS + "/" + plan, null)),
				"$.workouts[?(@.dayIndex == " + dayIndex + ")].id");
		return ids.get(0);
	}

	private List<Map<String, Object>> rows(String plan) {
		return jdbc.queryForList("SELECT id, day_index, scheduled_date, status FROM workout"
				+ " WHERE workout_plan_id = ?::uuid ORDER BY day_index, created_at, id", plan);
	}

	@Test
	void endUsesClientTimezone() throws Exception {
		String plan = clientPlan(2, 0, 1, 7);
		jdbc.update("UPDATE app_user SET timezone = 'Europe/Bucharest' WHERE id = ?", client.getId());
		// day 0 = 16 Nov PLANNED; day 1 moved to 10 Nov COMPLETED; day 7 moved to 17 Nov PLANNED.
		jdbc.update("UPDATE workout SET scheduled_date = DATE '2026-11-10', status = 'COMPLETED', started_at = now(), completed_at = now() WHERE id = ?::uuid",
				workoutOn(plan, 1));
		jdbc.update("UPDATE workout SET scheduled_date = DATE '2026-11-17' WHERE id = ?::uuid", workoutOn(plan, 7));
		clock.set(Instant.parse("2026-11-16T22:30:00Z"));

		send(coach, HttpMethod.POST, PLANS + "/" + plan + "/end", null).andExpect(status().isOk())
			.andExpect(jsonPath("$.status").value("ENDED"))
			.andExpect(jsonPath("$.weeks").value(2));

		List<Map<String, Object>> left = jdbc.queryForList(
				"SELECT scheduled_date::text AS d FROM workout WHERE workout_plan_id = ?::uuid ORDER BY 1", plan);
		assertEquals(List.of("2026-11-10", "2026-11-16"), left.stream().map(r -> r.get("d")).toList());
		assertEquals(1, jdbc.queryForObject(
				"SELECT count(*) FROM workout_plan WHERE id = ?::uuid AND status = 'ENDED' AND ended_at IS NOT NULL",
				Integer.class, plan));
	}

	@Test
	void endedPlanRejectsWrites() throws Exception {
		String plan = clientPlan(1, 0);
		send(coach, HttpMethod.POST, PLANS + "/" + plan + "/end", null).andExpect(status().isOk());
		send(coach, HttpMethod.POST, PLANS + "/" + plan + "/end", null).andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("PLAN_ENDED"));
		send(coach, HttpMethod.POST, PLANS + "/" + plan + "/start", "{\"startDate\":\"2026-12-07\"}")
			.andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("PLAN_ENDED"));
	}

	@Test
	void changeStartShiftsEveryDate() throws Exception {
		String plan = clientPlan(2, 0, 3, 9);
		send(coach, HttpMethod.POST, PLANS + "/" + plan + "/start", "{\"startDate\":\"2026-12-07\"}")
			.andExpect(status().isOk())
			.andExpect(jsonPath("$.startDate").value("2026-12-07"))
			.andExpect(jsonPath("$.endDate").value("2026-12-20"));
		for (Map<String, Object> row : rows(plan)) {
			int dayIndex = (Integer) row.get("day_index");
			assertEquals(java.time.LocalDate.parse("2026-12-07").plusDays(dayIndex).toString(),
					row.get("scheduled_date").toString());
		}
	}

	@Test
	void changeStartRules() throws Exception {
		String plan = clientPlan(1, 0, 1);
		send(coach, HttpMethod.POST, PLANS + "/" + plan + "/start", "{\"startDate\":\"2026-12-08\"}")
			.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[0].field").value("startDate"))
			.andExpect(jsonPath("$.errors[0].code").value("NOT_MONDAY"));
		jdbc.update("UPDATE workout SET status = 'SKIPPED' WHERE id = ?::uuid", workoutOn(plan, 1));
		send(coach, HttpMethod.POST, PLANS + "/" + plan + "/start", "{\"startDate\":\"2026-12-07\"}")
			.andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("PLAN_HAS_HISTORY"));
		send(coach, HttpMethod.POST, PLANS + "/" + template + "/start", "{\"startDate\":\"2026-12-07\"}")
			.andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("WORKOUT_PLAN_NOT_FOUND"));
		send(coach, HttpMethod.POST, PLANS + "/" + template + "/end", null).andExpect(status().isNotFound());
	}

	@Test
	void endPlanKeepsInProgressWorkout() throws Exception {
		String plan = clientPlan(1, 0, 1);
		clock.set(Instant.parse("2026-11-16T10:00:00Z"));
		String started = workoutOn(plan, 0);
		jdbc.update("UPDATE workout SET status = 'IN_PROGRESS', started_at = now() WHERE id = ?::uuid", started);
		// day 1 is PLANNED on 17 Nov; move it to today so only its status protects it.
		String plannedToday = workoutOn(plan, 1);
		jdbc.update("UPDATE workout SET scheduled_date = DATE '2026-11-16' WHERE id = ?::uuid", plannedToday);

		send(coach, HttpMethod.POST, PLANS + "/" + plan + "/end", null).andExpect(status().isOk());

		List<Map<String, Object>> left = jdbc.queryForList("SELECT id::text AS id, status FROM workout WHERE workout_plan_id = ?::uuid", plan);
		assertEquals(1, left.size());
		assertEquals(started, left.get(0).get("id"));
		assertEquals("IN_PROGRESS", left.get(0).get("status"));
		assertEquals(0, jdbc.queryForObject("SELECT count(*) FROM workout WHERE id = ?::uuid", Integer.class,
				plannedToday));
	}

	@Test
	void changeStartWaitsForClientStart() throws Exception {
		String plan = clientPlan(1, 0, 1);
		String started = workoutOn(plan, 0);

		MockHttpServletResponse coachResponse = raceClientStart(started,
				() -> send(coach, HttpMethod.POST, PLANS + "/" + plan + "/start", "{\"startDate\":\"2026-11-23\"}"));

		assertEquals(409, coachResponse.getStatus());
		assertTrue(coachResponse.getContentAsString().contains("PLAN_HAS_HISTORY"));
		Map<String, Object> row = jdbc.queryForMap("SELECT status, scheduled_date::text AS date FROM workout"
				+ " WHERE id = ?::uuid", started);
		assertEquals("IN_PROGRESS", row.get("status"));
		assertEquals(START, row.get("date"));
	}

	@Test
	void deletePlanWaitsForClientStart() throws Exception {
		String plan = clientPlan(1, 0, 1);
		String started = workoutOn(plan, 0);

		MockHttpServletResponse coachResponse = raceClientStart(started,
				() -> send(coach, HttpMethod.DELETE, PLANS + "/" + plan, null));

		assertEquals(409, coachResponse.getStatus());
		assertTrue(coachResponse.getContentAsString().contains("PLAN_HAS_HISTORY"));
		assertEquals("IN_PROGRESS", jdbc.queryForObject("SELECT status FROM workout WHERE id = ?::uuid",
				String.class, started));
		assertEquals(1, jdbc.queryForObject("SELECT count(*) FROM workout_set s JOIN workout_exercise we"
				+ " ON we.id = s.workout_exercise_id WHERE we.workout_id = ?::uuid", Integer.class, started));
	}

	@Test
	void deleteWeekWaitsForClientStart() throws Exception {
		String plan = clientPlan(2, 0, 7);
		String started = workoutOn(plan, 0);

		MockHttpServletResponse coachResponse = raceClientStart(started,
				() -> send(coach, HttpMethod.DELETE, PLANS + "/" + plan + "/weeks/1", null));

		assertEquals(409, coachResponse.getStatus());
		assertTrue(coachResponse.getContentAsString().contains("WORKOUT_NOT_PLANNED"));
		Map<String, Object> row = jdbc.queryForMap("SELECT status, day_index FROM workout WHERE id = ?::uuid",
				started);
		assertEquals("IN_PROGRESS", row.get("status"));
		assertEquals(0, row.get("day_index"));
		assertEquals(2, rows(plan).size());
	}

	/** Coach action that may fail with an exception (MockMvc). */
	private interface CoachCall {

		ResultActions perform() throws Exception;

	}

	/**
	 * The client's start holds the workout row while the coach's call runs; the start then commits. Returns the
	 * coach's response.
	 */
	private MockHttpServletResponse raceClientStart(String workoutId, CoachCall coachCall) throws Exception {
		AtomicReference<MockHttpServletResponse> response = new AtomicReference<>();
		Throwable outcome = RowLockRace.run(dataSource, "SELECT 1 FROM workout WHERE id = ? FOR UPDATE",
				"UPDATE workout SET status = 'IN_PROGRESS', started_at = now() WHERE id = ?",
				UUID.fromString(workoutId), () -> {
					try {
						response.set(coachCall.perform().andReturn().getResponse());
					}
					catch (Exception e) {
						throw new IllegalStateException(e);
					}
				});
		assertNull(outcome);
		return response.get();
	}

	@Test
	void changeStartRefusedWithSkippedWorkout() throws Exception {
		String plan = clientPlan(1, 0, 1);
		jdbc.update("UPDATE workout SET status = 'SKIPPED' WHERE id = ?::uuid", workoutOn(plan, 0));
		send(coach, HttpMethod.POST, PLANS + "/" + plan + "/start", "{\"startDate\":\"2026-12-07\"}")
			.andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("PLAN_HAS_HISTORY"));
	}

	@Test
	void deleteClientPlan() throws Exception {
		String plan = clientPlan(1, 0, 1);
		send(coach, HttpMethod.DELETE, PLANS + "/" + plan, null).andExpect(status().isNoContent());
		send(coach, HttpMethod.GET, "/api/v1/coach/calendar?from=2026-11-16&to=2026-11-29", null)
			.andExpect(jsonPath("$", hasSize(0)));
		assertEquals(0, jdbc.queryForObject("SELECT count(*) FROM workout WHERE workout_plan_id = ?::uuid",
				Integer.class, plan));

		String second = id(send(coach, HttpMethod.POST, PLANS + "/" + template + "/assign",
				"{\"clientId\":\"" + client.getId() + "\",\"startDate\":\"" + START + "\"}"));
		jdbc.update("UPDATE workout SET status = 'COMPLETED', started_at = now(), completed_at = now() WHERE workout_plan_id = ?::uuid", second);
		send(coach, HttpMethod.DELETE, PLANS + "/" + second, null).andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("PLAN_HAS_HISTORY"));

		String third = id(send(coach, HttpMethod.POST, PLANS + "/" + template + "/assign",
				"{\"clientId\":\"" + client.getId() + "\",\"startDate\":\"" + START + "\"}"));
		send(coach, HttpMethod.POST, PLANS + "/" + third + "/end", null).andExpect(status().isOk());
		jdbc.update("UPDATE coach_client SET status = 'PAUSED' WHERE client_id = ?", client.getId());
		send(coach, HttpMethod.DELETE, PLANS + "/" + third, null).andExpect(status().isNotFound());
		jdbc.update("UPDATE coach_client SET status = 'ACTIVE' WHERE client_id = ?", client.getId());
		send(coach, HttpMethod.DELETE, PLANS + "/" + third, null).andExpect(status().isNoContent());
	}

	@Test
	void deletingTemplateKeepsClientPlans() throws Exception {
		String plan = clientPlan(1, 0, 1);
		send(coach, HttpMethod.DELETE, PLANS + "/" + template, null).andExpect(status().isNoContent());
		send(coach, HttpMethod.GET, PLANS + "/" + plan, null).andExpect(status().isOk())
			.andExpect(jsonPath("$.workouts", hasSize(2)))
			.andExpect(jsonPath("$.sourceTemplateId").doesNotExist());
	}

}
