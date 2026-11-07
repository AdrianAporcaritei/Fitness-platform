package com.anafitlab.backend.workout;

import static org.hamcrest.Matchers.hasSize;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Duration;
import java.time.Instant;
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
import com.anafitlab.backend.support.MutableClock;
import com.anafitlab.backend.support.TestFixtures;
import com.jayway.jsonpath.JsonPath;

class PlanWeeksTest extends IntegrationTestBase {

	private static final String BENCH = "e0000000-0000-4000-8000-000000000001";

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

	private String id(ResultActions result) throws Exception {
		return JsonPath.read(result.andReturn().getResponse().getContentAsString(), "$.id");
	}

	private String library(AppUser coach, String name) throws Exception {
		String json = "{\"name\":\"" + name + "\",\"exercises\":[{\"exerciseId\":\"" + BENCH
				+ "\",\"supersetGroup\":null,\"sets\":[{\"setType\":\"WORKING\",\"reps\":10}]}]}";
		return id(send(coach, HttpMethod.POST, LIBRARY, json).andExpect(status().isCreated()));
	}

	private String plan(AppUser coach, int weeks) throws Exception {
		String plan = id(send(coach, HttpMethod.POST, PLANS, "{\"name\":\"P\"}").andExpect(status().isCreated()));
		jdbc.update("UPDATE workout_plan SET weeks = ? WHERE id = ?::uuid", weeks, plan);
		return plan;
	}

	/** Adds a workout named name to the plan on the day, returning its plan-workout id. */
	private String put(AppUser coach, String plan, String name, int day) throws Exception {
		String lib = library(coach, name);
		String body = "{\"libraryWorkoutId\":\"" + lib + "\",\"dayIndex\":" + day + "}";
		String response = send(coach, HttpMethod.POST, PLANS + "/" + plan + "/workouts", body)
			.andExpect(status().isCreated()).andReturn().getResponse().getContentAsString();
		List<String> ids = JsonPath.read(response, "$.workouts[?(@.dayIndex==" + day + ")].id");
		return ids.get(ids.size() - 1);
	}

	private String get(AppUser coach, String plan) throws Exception {
		return send(coach, HttpMethod.GET, PLANS + "/" + plan, null).andExpect(status().isOk()).andReturn()
			.getResponse().getContentAsString();
	}

	private static List<String> names(String json, int day) {
		return JsonPath.read(json, "$.workouts[?(@.dayIndex==" + day + ")].name");
	}

	private static List<String> ids(String json, int day) {
		return JsonPath.read(json, "$.workouts[?(@.dayIndex==" + day + ")].id");
	}

	private ResultActions post(AppUser coach, String plan, String suffix) throws Exception {
		return send(coach, HttpMethod.POST, PLANS + "/" + plan + "/weeks" + suffix, null);
	}

	@Test
	void addWeekAppendsEmptyWeek() throws Exception {
		AppUser coach = coach("c@x.test");
		String plan = plan(coach, 1);
		put(coach, plan, "A", 0);
		Instant before = Instant.parse(JsonPath.read(get(coach, plan), "$.updatedAt"));
		post(coach, plan, "").andExpect(status().isOk()).andExpect(jsonPath("$.weeks").value(2))
			.andExpect(jsonPath("$.workouts", hasSize(1)));
		String after = get(coach, plan);
		assertEquals(2, (int) JsonPath.read(after, "$.weeks"));
		assertTrue(Instant.parse(JsonPath.<String>read(after, "$.updatedAt")).isAfter(before));
	}

	@Test
	void fiftyThirdWeekIsRejected() throws Exception {
		AppUser coach = coach("c@x.test");
		String plan = plan(coach, 52);
		post(coach, plan, "").andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("PLAN_MAX_WEEKS"));
		post(coach, plan, "/1/duplicate").andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("PLAN_MAX_WEEKS"));
		assertEquals(52, (int) JsonPath.read(get(coach, plan), "$.weeks"));
	}

	@Test
	void duplicateWeekKeepsOrder() throws Exception {
		AppUser coach = coach("c@x.test");
		String plan = plan(coach, 3);
		put(coach, plan, "A", 7);
		put(coach, plan, "B", 7);
		put(coach, plan, "C", 7);
		put(coach, plan, "D", 11);
		put(coach, plan, "Other", 0);
		post(coach, plan, "/2/duplicate").andExpect(status().isOk()).andExpect(jsonPath("$.weeks").value(4));
		String json = get(coach, plan);
		assertEquals(4, (int) JsonPath.read(json, "$.weeks"));
		assertEquals(List.of("A", "B", "C"), names(json, 21));
		assertEquals(List.of("D"), names(json, 25));
		assertEquals(List.of("A", "B", "C"), names(json, 7));
		assertEquals(List.of("Other"), names(json, 0));
		List<String> copies = ids(json, 21);
		assertTrue(copies.stream().noneMatch(ids(json, 7)::contains));
		// Editing a copy leaves the source week alone.
		String edit = "{\"name\":\"Changed\",\"exercises\":[{\"exerciseId\":\"" + BENCH
				+ "\",\"supersetGroup\":null,\"sets\":[{\"setType\":\"WORKING\",\"reps\":5}]}]}";
		send(coach, HttpMethod.PUT, PLANS + "/" + plan + "/workouts/" + copies.get(0), edit)
			.andExpect(status().isOk());
		String after = get(coach, plan);
		assertEquals(List.of("A", "B", "C"), names(after, 7));
		assertEquals(List.of("Changed", "B", "C"), names(after, 21));
		// The copies were created strictly in order, not just returned in a lucky order.
		List<Instant> byOrder = jdbc.queryForList(
				"SELECT created_at FROM workout WHERE workout_plan_id = ?::uuid AND day_index = 21 "
						+ "AND name IN ('Changed','B','C') ORDER BY CASE name WHEN 'Changed' THEN 1 WHEN 'B' THEN 2 ELSE 3 END",
				Instant.class, plan);
		assertEquals(3, byOrder.size());
		assertTrue(byOrder.get(0).isBefore(byOrder.get(1)) && byOrder.get(1).isBefore(byOrder.get(2)));
	}

	@Test
	void duplicateWeekCoversExactlyThatWeek() throws Exception {
		AppUser coach = coach("c@x.test");
		String plan = plan(coach, 3);
		put(coach, plan, "D6", 6);
		put(coach, plan, "D7", 7);
		put(coach, plan, "D13", 13);
		put(coach, plan, "D14", 14);
		post(coach, plan, "/2/duplicate").andExpect(status().isOk()).andExpect(jsonPath("$.weeks").value(4));
		String json = get(coach, plan);
		assertEquals(4, (int) JsonPath.read(json, "$.weeks"));
		assertEquals(6, ((List<?>) JsonPath.read(json, "$.workouts")).size());
		assertEquals(List.of("D6"), names(json, 6));
		assertEquals(List.of("D7"), names(json, 7));
		assertEquals(List.of("D13"), names(json, 13));
		assertEquals(List.of("D14"), names(json, 14));
		assertEquals(List.of("D7"), names(json, 21));
		assertEquals(List.of("D13"), names(json, 27));
		assertEquals(List.of(), names(json, 20));
		assertEquals(List.of(), names(json, 28));
	}

	@Test
	void deleteWeekRespectsWeekdayEdges() throws Exception {
		AppUser coach = coach("c@x.test");
		String plan = plan(coach, 4);
		put(coach, plan, "D6", 6);
		put(coach, plan, "D7", 7);
		put(coach, plan, "D13", 13);
		put(coach, plan, "D14", 14);
		put(coach, plan, "D20", 20);
		send(coach, HttpMethod.DELETE, PLANS + "/" + plan + "/weeks/2", null).andExpect(status().isOk())
			.andExpect(jsonPath("$.weeks").value(3));
		String json = get(coach, plan);
		assertEquals(3, (int) JsonPath.read(json, "$.weeks"));
		assertEquals(3, ((List<?>) JsonPath.read(json, "$.workouts")).size());
		assertEquals(List.of("D6"), names(json, 6));
		assertEquals(List.of("D14"), names(json, 7));
		assertEquals(List.of("D20"), names(json, 13));
		assertEquals(List.of(), names(json, 14));
		assertEquals(List.of(), names(json, 20));
	}

	@Test
	void deleteMiddleWeekShiftsLaterWeeks() throws Exception {
		AppUser coach = coach("c@x.test");
		String plan = plan(coach, 4);
		for (int w = 1; w <= 4; w++) {
			put(coach, plan, "Week " + w, (w - 1) * 7 + 2);
		}
		Instant before = Instant.parse(JsonPath.read(get(coach, plan), "$.updatedAt"));
		send(coach, HttpMethod.DELETE, PLANS + "/" + plan + "/weeks/2", null).andExpect(status().isOk())
			.andExpect(jsonPath("$.weeks").value(3));
		String json = get(coach, plan);
		assertEquals(3, (int) JsonPath.read(json, "$.weeks"));
		assertEquals(List.of("Week 1"), names(json, 2));
		assertEquals(List.of("Week 3"), names(json, 9));
		assertEquals(List.of("Week 4"), names(json, 16));
		assertEquals(3, ((List<?>) JsonPath.read(json, "$.workouts")).size());
		assertTrue(Instant.parse(JsonPath.<String>read(json, "$.updatedAt")).isAfter(before));
	}

	@Test
	void deleteLastWeekShiftsNothing() throws Exception {
		AppUser coach = coach("c@x.test");
		String plan = plan(coach, 3);
		put(coach, plan, "W1", 1);
		put(coach, plan, "W2", 8);
		put(coach, plan, "W3", 15);
		send(coach, HttpMethod.DELETE, PLANS + "/" + plan + "/weeks/3", null).andExpect(status().isOk());
		String json = get(coach, plan);
		assertEquals(2, (int) JsonPath.read(json, "$.weeks"));
		assertEquals(List.of("W1"), names(json, 1));
		assertEquals(List.of("W2"), names(json, 8));
		assertEquals(2, ((List<?>) JsonPath.read(json, "$.workouts")).size());
	}

	@Test
	void lastWeekCannotBeDeleted() throws Exception {
		AppUser coach = coach("c@x.test");
		String plan = plan(coach, 1);
		send(coach, HttpMethod.DELETE, PLANS + "/" + plan + "/weeks/1", null).andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("PLAN_LAST_WEEK"));
		assertEquals(1, (int) JsonPath.read(get(coach, plan), "$.weeks"));
	}

	@Test
	void unknownWeekIs404() throws Exception {
		AppUser coach = coach("c@x.test");
		String plan = plan(coach, 2);
		for (int week : new int[] { 0, 3 }) {
			post(coach, plan, "/" + week + "/duplicate").andExpect(status().isNotFound())
				.andExpect(jsonPath("$.code").value("WORKOUT_PLAN_NOT_FOUND"));
			send(coach, HttpMethod.DELETE, PLANS + "/" + plan + "/weeks/" + week, null)
				.andExpect(status().isNotFound()).andExpect(jsonPath("$.code").value("WORKOUT_PLAN_NOT_FOUND"));
		}
	}

	@Test
	void otherCoachGets404() throws Exception {
		AppUser owner = coach("o@x.test");
		AppUser other = coach("x@x.test");
		String plan = plan(owner, 2);
		post(other, plan, "").andExpect(status().isNotFound());
		post(other, plan, "/1/duplicate").andExpect(status().isNotFound());
		send(other, HttpMethod.DELETE, PLANS + "/" + plan + "/weeks/1", null).andExpect(status().isNotFound());
		assertNotEquals(3, (int) JsonPath.read(get(owner, plan), "$.weeks"));
		assertEquals(2, (int) JsonPath.read(get(owner, plan), "$.weeks"));
	}

}
