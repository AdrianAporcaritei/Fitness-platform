package com.anafitlab.backend.workout;

import static org.hamcrest.Matchers.hasSize;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Duration;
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

/** Client-plan workouts seen and edited through the calendar and the booking endpoints. */
class ClientPlanCalendarTest extends IntegrationTestBase {

	private static final String BENCH = "e0000000-0000-4000-8000-000000000001";

	private static final String PLANS = "/api/v1/coach/workout-plans";

	private static final String LIBRARY = "/api/v1/coach/workouts";

	private static final String BOOKINGS = "/api/v1/coach/scheduled-workouts";

	private static final String CALENDAR = "/api/v1/coach/calendar";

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

	/** A PUT body for the booking endpoint; {@code time} null means untimed. */
	private static String scheduled(String date, String name, int reps, String time, Integer duration) {
		return "{\"name\":\"" + name + "\",\"scheduledDate\":\"" + date + "\",\"exercises\":[{\"exerciseId\":\""
				+ BENCH + "\",\"supersetGroup\":null,\"sets\":[{\"setType\":\"WORKING\",\"reps\":" + reps + "}]}]"
				+ (time == null ? "" : ",\"startTime\":\"" + time + "\",\"durationMinutes\":" + duration) + "}";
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
	 * Coach, ACTIVE client, a library workout "A" and a template "Plan" of {@code weeks} weeks holding a copy
	 * of "A" on each of {@code days}; returns the client plan assigned from {@link #START}.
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
		return jdbc.queryForList("SELECT id, name, day_index, scheduled_date, status, created_at FROM workout"
				+ " WHERE workout_plan_id = ?::uuid ORDER BY day_index, created_at, id", plan);
	}

	private String book(String date) throws Exception {
		return id(send(coach, HttpMethod.POST, BOOKINGS, "{\"clientId\":\"" + client.getId() + "\",\"workoutId\":\""
				+ lib + "\",\"date\":\"" + date + "\"}").andExpect(status().isCreated()));
	}

	@Test
	void calendarShowsPlanFields() throws Exception {
		String plan = clientPlan(2, 2);
		String planWorkout = workoutOn(plan, 2);
		String booking = book("2026-11-17");

		send(coach, HttpMethod.GET, CALENDAR + "?from=2026-11-16&to=2026-11-22", null).andExpect(status().isOk())
			.andExpect(jsonPath("$", hasSize(2)))
			.andExpect(jsonPath("$[0].id").value(booking))
			.andExpect(jsonPath("$[0].planId").doesNotExist())
			.andExpect(jsonPath("$[0].planName").doesNotExist())
			.andExpect(jsonPath("$[0].dayIndex").doesNotExist())
			.andExpect(jsonPath("$[1].id").value(planWorkout))
			.andExpect(jsonPath("$[1].date").value("2026-11-18"))
			.andExpect(jsonPath("$[1].planId").value(plan))
			.andExpect(jsonPath("$[1].planName").value("Plan"))
			.andExpect(jsonPath("$[1].dayIndex").value(2));

		send(coach, HttpMethod.GET, BOOKINGS + "/" + planWorkout, null).andExpect(status().isOk())
			.andExpect(jsonPath("$.planId").value(plan))
			.andExpect(jsonPath("$.planName").value("Plan"))
			.andExpect(jsonPath("$.dayIndex").value(2));
		send(coach, HttpMethod.GET, BOOKINGS + "/" + booking, null).andExpect(status().isOk())
			.andExpect(jsonPath("$.planId").doesNotExist())
			.andExpect(jsonPath("$.planName").doesNotExist())
			.andExpect(jsonPath("$.dayIndex").doesNotExist());
	}

	@Test
	void calendarMoveRespectsPlanRange() throws Exception {
		String plan = clientPlan(2, 0);
		String workout = workoutOn(plan, 0);
		List<Map<String, Object>> before = rows(plan);

		for (String date : List.of("2026-11-30", "2026-11-15")) {
			send(coach, HttpMethod.PUT, BOOKINGS + "/" + workout, scheduled(date, "Moved", 3, null, null))
				.andExpect(status().isBadRequest())
				.andExpect(jsonPath("$.errors[0].field").value("scheduledDate"))
				.andExpect(jsonPath("$.errors[0].code").value("OUT_OF_RANGE"));
			assertEquals(before, rows(plan));
		}

		send(coach, HttpMethod.PUT, BOOKINGS + "/" + workout, scheduled("2026-11-29", "Moved", 3, null, null))
			.andExpect(status().isOk())
			.andExpect(jsonPath("$.scheduledDate").value("2026-11-29"))
			.andExpect(jsonPath("$.dayIndex").value(13))
			.andExpect(jsonPath("$.planId").value(plan));
		send(coach, HttpMethod.GET, PLANS + "/" + plan, null).andExpect(status().isOk())
			.andExpect(jsonPath("$.workouts", hasSize(1)))
			.andExpect(jsonPath("$.workouts[0].id").value(workout))
			.andExpect(jsonPath("$.workouts[0].dayIndex").value(13))
			.andExpect(jsonPath("$.workouts[0].scheduledDate").value("2026-11-29"));
	}

	@Test
	void calendarMoveLandsLastInItsDay() throws Exception {
		String plan = clientPlan(1, 0, 3);
		String moved = workoutOn(plan, 0);
		String stayed = workoutOn(plan, 3);
		send(coach, HttpMethod.PUT, BOOKINGS + "/" + moved, scheduled("2026-11-19", "A", 10, null, null))
			.andExpect(status().isOk());
		send(coach, HttpMethod.GET, PLANS + "/" + plan, null).andExpect(jsonPath("$.workouts", hasSize(2)))
			.andExpect(jsonPath("$.workouts[0].id").value(stayed))
			.andExpect(jsonPath("$.workouts[1].id").value(moved))
			.andExpect(jsonPath("$.workouts[1].dayIndex").value(3));
	}

	@Test
	void calendarMoveIntoFullDay() throws Exception {
		String plan = clientPlan(1, 0, 3, 3, 3, 3, 3);
		String workout = workoutOn(plan, 0);
		List<Map<String, Object>> before = rows(plan);
		send(coach, HttpMethod.PUT, BOOKINGS + "/" + workout, scheduled("2026-11-19", "A", 10, null, null))
			.andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("PLAN_DAY_FULL"));
		assertEquals(before, rows(plan));

		// Editing a workout that is already in the full day, without moving it, is fine.
		send(coach, HttpMethod.PUT, BOOKINGS + "/" + workoutOn(plan, 3), scheduled("2026-11-19", "Same", 4, null, null))
			.andExpect(status().isOk())
			.andExpect(jsonPath("$.name").value("Same"))
			.andExpect(jsonPath("$.dayIndex").value(3));
	}

	@Test
	void calendarEditsPlanWorkout() throws Exception {
		String plan = clientPlan(2, 1);
		String templateBefore = json(send(coach, HttpMethod.GET, PLANS + "/" + template, null));
		String templateWorkout = JsonPath.read(templateBefore, "$.workouts[0].id");
		String templateWorkoutBefore = json(
				send(coach, HttpMethod.GET, PLANS + "/" + template + "/workouts/" + templateWorkout, null));
		String updatedBefore = JsonPath.read(json(send(coach, HttpMethod.GET, PLANS + "/" + plan, null)), "$.updatedAt");
		String workout = workoutOn(plan, 1);

		send(coach, HttpMethod.PUT, BOOKINGS + "/" + workout, scheduled("2026-11-17", "Edited", 6, "07:00", 60))
			.andExpect(status().isOk())
			.andExpect(jsonPath("$.name").value("Edited"))
			.andExpect(jsonPath("$.startTime").value("07:00"))
			.andExpect(jsonPath("$.durationMinutes").value(60))
			.andExpect(jsonPath("$.exercises[0].sets[0].reps").value(6))
			.andExpect(jsonPath("$.dayIndex").value(1));
		send(coach, HttpMethod.GET, BOOKINGS + "/" + workout, null).andExpect(jsonPath("$.name").value("Edited"))
			.andExpect(jsonPath("$.startTime").value("07:00"))
			.andExpect(jsonPath("$.durationMinutes").value(60));

		String planAfter = json(send(coach, HttpMethod.GET, PLANS + "/" + plan, null));
		assertEquals("Edited", JsonPath.read(planAfter, "$.workouts[0].name"));
		assertEquals(false, updatedBefore.equals(JsonPath.read(planAfter, "$.updatedAt")));
		assertEquals(templateBefore, json(send(coach, HttpMethod.GET, PLANS + "/" + template, null)));
		assertEquals(templateWorkoutBefore,
				json(send(coach, HttpMethod.GET, PLANS + "/" + template + "/workouts/" + templateWorkout, null)));
	}

	@Test
	void calendarDeleteRemovesFromPlan() throws Exception {
		String plan = clientPlan(1, 0, 2);
		String workout = workoutOn(plan, 0);
		send(coach, HttpMethod.DELETE, BOOKINGS + "/" + workout, null).andExpect(status().isNoContent());
		send(coach, HttpMethod.GET, PLANS + "/" + plan, null).andExpect(status().isOk())
			.andExpect(jsonPath("$.workouts", hasSize(1)))
			.andExpect(jsonPath("$.workouts[0].dayIndex").value(2));
		send(coach, HttpMethod.GET, BOOKINGS + "/" + workout, null).andExpect(status().isNotFound());
	}

	@Test
	void calendarLockedAndEnded() throws Exception {
		String plan = clientPlan(1, 0, 1);
		String skipped = workoutOn(plan, 0);
		String planned = workoutOn(plan, 1);
		jdbc.update("UPDATE workout SET status = 'SKIPPED' WHERE id = ?::uuid", skipped);
		send(coach, HttpMethod.PUT, BOOKINGS + "/" + skipped, scheduled("2026-11-16", "X", 3, null, null))
			.andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("WORKOUT_NOT_PLANNED"));
		send(coach, HttpMethod.DELETE, BOOKINGS + "/" + skipped, null).andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("WORKOUT_NOT_PLANNED"));

		jdbc.update("UPDATE coach_client SET status = 'PAUSED' WHERE client_id = ?", client.getId());
		send(coach, HttpMethod.GET, BOOKINGS + "/" + planned, null).andExpect(status().isOk());
		send(coach, HttpMethod.PUT, BOOKINGS + "/" + planned, scheduled("2026-11-17", "X", 3, null, null))
			.andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("WORKOUT_NOT_FOUND"));
		send(coach, HttpMethod.DELETE, BOOKINGS + "/" + planned, null).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("WORKOUT_NOT_FOUND"));

		jdbc.update("UPDATE coach_client SET status = 'ACTIVE' WHERE client_id = ?", client.getId());
		jdbc.update("UPDATE workout_plan SET status = 'ENDED', ended_at = now() WHERE id = ?::uuid", plan);
		send(coach, HttpMethod.PUT, BOOKINGS + "/" + planned, scheduled("2026-11-17", "X", 3, null, null))
			.andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("PLAN_ENDED"));
		send(coach, HttpMethod.DELETE, BOOKINGS + "/" + planned, null).andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("PLAN_ENDED"));

		send(coach, HttpMethod.GET, PLANS + "/" + plan, null).andExpect(jsonPath("$.workouts", hasSize(2)))
			.andExpect(jsonPath("$.workouts[1].name").value("A"));
	}

	@Test
	void plainSkippedBookingIsLocked() throws Exception {
		clientPlan(1);
		String booking = book("2026-11-17");
		jdbc.update("UPDATE workout SET status = 'SKIPPED' WHERE id = ?::uuid", booking);
		send(coach, HttpMethod.PUT, BOOKINGS + "/" + booking, scheduled("2026-12-30", "Moved", 3, null, null))
			.andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("WORKOUT_NOT_PLANNED"));
		send(coach, HttpMethod.DELETE, BOOKINGS + "/" + booking, null).andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("WORKOUT_NOT_PLANNED"));
	}

}
