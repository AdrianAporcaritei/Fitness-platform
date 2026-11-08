package com.anafitlab.backend.workout;

import static org.hamcrest.Matchers.hasSize;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.Map;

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
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.MutableClock;
import com.anafitlab.backend.support.TestFixtures;
import com.jayway.jsonpath.JsonPath;

/** Grid operations on a client plan keep scheduled dates in sync and respect history, end and access. */
class ClientPlanGridTest extends IntegrationTestBase {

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
	void addCopiesDated() throws Exception {
		String plan = clientPlan(2);
		send(coach, HttpMethod.POST, PLANS + "/" + plan + "/workouts", addBody(lib, 9))
			.andExpect(status().isCreated())
			.andExpect(jsonPath("$.workouts", hasSize(1)))
			.andExpect(jsonPath("$.workouts[0].dayIndex").value(9))
			.andExpect(jsonPath("$.workouts[0].scheduledDate").value("2026-11-25"))
			.andExpect(jsonPath("$.workouts[0].status").value("PLANNED"));
		send(coach, HttpMethod.GET, "/api/v1/coach/calendar?from=2026-11-16&to=2026-11-29", null)
			.andExpect(status().isOk())
			.andExpect(jsonPath("$", hasSize(1)))
			.andExpect(jsonPath("$[0].date").value("2026-11-25"));
	}

	@Test
	void moveKeepsDateInSync() throws Exception {
		String plan = clientPlan(2, 0);
		String workout = workoutOn(plan, 0);
		send(coach, HttpMethod.POST, PLANS + "/" + plan + "/workouts/" + workout + "/move", day(13))
			.andExpect(status().isOk())
			.andExpect(jsonPath("$.workouts[0].dayIndex").value(13))
			.andExpect(jsonPath("$.workouts[0].scheduledDate").value("2026-11-29"));
		assertEquals("2026-11-29", rows(plan).get(0).get("scheduled_date").toString());
	}

	@Test
	void duplicateWeekDatesCopies() throws Exception {
		String plan = clientPlan(2, 0, 3);
		send(coach, HttpMethod.POST, PLANS + "/" + plan + "/weeks/1/duplicate", null).andExpect(status().isOk())
			.andExpect(jsonPath("$.weeks").value(3))
			.andExpect(jsonPath("$.endDate").value("2026-12-06"))
			.andExpect(jsonPath("$.workouts", hasSize(4)))
			.andExpect(jsonPath("$.workouts[2].dayIndex").value(14))
			.andExpect(jsonPath("$.workouts[2].scheduledDate").value("2026-11-30"))
			.andExpect(jsonPath("$.workouts[2].status").value("PLANNED"))
			.andExpect(jsonPath("$.workouts[3].dayIndex").value(17))
			.andExpect(jsonPath("$.workouts[3].scheduledDate").value("2026-12-03"))
			.andExpect(jsonPath("$.workouts[3].status").value("PLANNED"));
	}

	@Test
	void deleteWeekShiftsDates() throws Exception {
		String plan = clientPlan(3, 0, 8, 15, 20);
		send(coach, HttpMethod.DELETE, PLANS + "/" + plan + "/weeks/2", null).andExpect(status().isOk())
			.andExpect(jsonPath("$.weeks").value(2))
			.andExpect(jsonPath("$.endDate").value("2026-11-29"))
			.andExpect(jsonPath("$.workouts", hasSize(3)))
			.andExpect(jsonPath("$.workouts[0].dayIndex").value(0))
			.andExpect(jsonPath("$.workouts[0].scheduledDate").value("2026-11-16"))
			.andExpect(jsonPath("$.workouts[1].dayIndex").value(8))
			.andExpect(jsonPath("$.workouts[1].scheduledDate").value("2026-11-24"))
			.andExpect(jsonPath("$.workouts[2].dayIndex").value(13))
			.andExpect(jsonPath("$.workouts[2].scheduledDate").value("2026-11-29"));
	}

	@Test
	void deleteWeekBlockedByLaterHistoryChangesNothing() throws Exception {
		String plan = clientPlan(3, 0, 8, 15);
		jdbc.update("UPDATE workout SET status = 'COMPLETED', started_at = now(), completed_at = now() WHERE workout_plan_id = ?::uuid AND day_index = 15",
				plan);
		List<Map<String, Object>> before = rows(plan);

		send(coach, HttpMethod.DELETE, PLANS + "/" + plan + "/weeks/2", null).andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("WORKOUT_NOT_PLANNED"));

		assertEquals(before, rows(plan));
		send(coach, HttpMethod.GET, PLANS + "/" + plan, null).andExpect(status().isOk())
			.andExpect(jsonPath("$.weeks").value(3))
			.andExpect(jsonPath("$.endDate").value("2026-12-06"));
		// History before the deleted week does not block it.
		jdbc.update("UPDATE workout SET status = 'PLANNED', started_at = NULL, completed_at = NULL WHERE workout_plan_id = ?::uuid", plan);
		jdbc.update("UPDATE workout SET status = 'SKIPPED' WHERE workout_plan_id = ?::uuid AND day_index = 0", plan);
		send(coach, HttpMethod.DELETE, PLANS + "/" + plan + "/weeks/2", null).andExpect(status().isOk());
	}

	@Test
	void lockedWorkoutsCannotChange() throws Exception {
		String plan = clientPlan(1, 0, 1, 2);
		jdbc.update("UPDATE workout SET status = 'COMPLETED', started_at = now(), completed_at = now() WHERE workout_plan_id = ?::uuid AND day_index = 0",
				plan);
		jdbc.update("UPDATE workout SET status = 'SKIPPED' WHERE workout_plan_id = ?::uuid AND day_index = 1", plan);
		for (int d : new int[] { 0, 1 }) {
			String path = PLANS + "/" + plan + "/workouts/" + workoutOn(plan, d);
			send(coach, HttpMethod.PUT, path, body("X", 5)).andExpect(status().isConflict())
				.andExpect(jsonPath("$.code").value("WORKOUT_NOT_PLANNED"));
			send(coach, HttpMethod.POST, path + "/move", day(5)).andExpect(status().isConflict())
				.andExpect(jsonPath("$.code").value("WORKOUT_NOT_PLANNED"));
			send(coach, HttpMethod.DELETE, path, null).andExpect(status().isConflict())
				.andExpect(jsonPath("$.code").value("WORKOUT_NOT_PLANNED"));
		}

		// A PLANNED workout whose date has passed is still editable.
		clock.set(Instant.parse("2026-12-01T10:00:00Z"));
		String path = PLANS + "/" + plan + "/workouts/" + workoutOn(plan, 2);
		send(coach, HttpMethod.PUT, path, body("Late", 5)).andExpect(status().isOk())
			.andExpect(jsonPath("$.name").value("Late"));
		send(coach, HttpMethod.POST, path + "/move", day(6)).andExpect(status().isOk());
		assertEquals("2026-11-22", rows(plan).get(2).get("scheduled_date").toString());
	}

	@Test
	void endedPlanIsReadOnly() throws Exception {
		String plan = clientPlan(2, 0);
		String path = PLANS + "/" + plan + "/workouts/" + workoutOn(plan, 0);
		jdbc.update("UPDATE workout_plan SET status = 'ENDED', ended_at = now() WHERE id = ?::uuid", plan);

		for (ResultActions result : List.of(
				send(coach, HttpMethod.POST, PLANS + "/" + plan + "/workouts", addBody(lib, 1)),
				send(coach, HttpMethod.POST, path + "/move", day(2)),
				send(coach, HttpMethod.DELETE, path, null),
				send(coach, HttpMethod.PUT, path, body("X", 5)),
				send(coach, HttpMethod.POST, PLANS + "/" + plan + "/weeks", null),
				send(coach, HttpMethod.POST, PLANS + "/" + plan + "/weeks/1/duplicate", null),
				send(coach, HttpMethod.DELETE, PLANS + "/" + plan + "/weeks/2", null),
				send(coach, HttpMethod.PUT, PLANS + "/" + plan, "{\"name\":\"Renamed\"}"))) {
			result.andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("PLAN_ENDED"));
		}
		send(coach, HttpMethod.GET, PLANS + "/" + plan, null).andExpect(status().isOk())
			.andExpect(jsonPath("$.name").value("Plan"))
			.andExpect(jsonPath("$.weeks").value(2))
			.andExpect(jsonPath("$.workouts", hasSize(1)))
			.andExpect(jsonPath("$.workouts[0].dayIndex").value(0));
	}

	@Test
	void pausedClientPlanIsReadOnly() throws Exception {
		String plan = clientPlan(2, 0);
		String path = PLANS + "/" + plan + "/workouts/" + workoutOn(plan, 0);
		jdbc.update("UPDATE coach_client SET status = 'PAUSED' WHERE client_id = ?", client.getId());

		send(coach, HttpMethod.GET, PLANS + "/" + plan, null).andExpect(status().isOk());
		send(coach, HttpMethod.GET, path, null).andExpect(status().isOk());
		for (ResultActions result : List.of(
				send(coach, HttpMethod.POST, PLANS + "/" + plan + "/workouts", addBody(lib, 1)),
				send(coach, HttpMethod.POST, path + "/move", day(2)),
				send(coach, HttpMethod.DELETE, path, null),
				send(coach, HttpMethod.PUT, path, body("X", 5)),
				send(coach, HttpMethod.POST, PLANS + "/" + plan + "/weeks", null),
				send(coach, HttpMethod.POST, PLANS + "/" + plan + "/weeks/1/duplicate", null),
				send(coach, HttpMethod.DELETE, PLANS + "/" + plan + "/weeks/2", null),
				send(coach, HttpMethod.PUT, PLANS + "/" + plan, "{\"name\":\"Renamed\"}"))) {
			result.andExpect(status().isNotFound()).andExpect(jsonPath("$.code").value("WORKOUT_PLAN_NOT_FOUND"));
		}
		send(coach, HttpMethod.GET, PLANS + "/" + plan, null).andExpect(jsonPath("$.name").value("Plan"))
			.andExpect(jsonPath("$.weeks").value(2))
			.andExpect(jsonPath("$.workouts", hasSize(1)));
	}

	@Test
	void templateUnaffectedByClientPlanEdits() throws Exception {
		String plan = clientPlan(2, 0, 8);
		String before = json(send(coach, HttpMethod.GET, PLANS + "/" + template, null).andExpect(status().isOk()));
		String templateWorkout = JsonPath.read(before, "$.workouts[0].id");
		String workoutBefore = json(send(coach, HttpMethod.GET, PLANS + "/" + template + "/workouts/" + templateWorkout,
				null));

		String copy = PLANS + "/" + plan + "/workouts/" + workoutOn(plan, 0);
		send(coach, HttpMethod.PUT, copy, body("Edited", 3)).andExpect(status().isOk());
		send(coach, HttpMethod.POST, copy + "/move", day(4)).andExpect(status().isOk());
		send(coach, HttpMethod.POST, PLANS + "/" + plan + "/workouts", addBody(lib, 2)).andExpect(status().isCreated());
		send(coach, HttpMethod.POST, PLANS + "/" + plan + "/weeks/1/duplicate", null).andExpect(status().isOk());
		send(coach, HttpMethod.POST, PLANS + "/" + plan + "/weeks", null).andExpect(status().isOk());
		send(coach, HttpMethod.DELETE, PLANS + "/" + plan + "/weeks/2", null).andExpect(status().isOk());
		send(coach, HttpMethod.DELETE, PLANS + "/" + plan + "/workouts/" + workoutOn(plan, 2), null)
			.andExpect(status().isOk());
		send(coach, HttpMethod.PUT, PLANS + "/" + plan, "{\"name\":\"Renamed\"}").andExpect(status().isOk());

		assertEquals(before, json(send(coach, HttpMethod.GET, PLANS + "/" + template, null)));
		assertEquals(workoutBefore,
				json(send(coach, HttpMethod.GET, PLANS + "/" + template + "/workouts/" + templateWorkout, null)));
	}

}
