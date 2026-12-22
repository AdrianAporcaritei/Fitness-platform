package com.anafitlab.backend.workout;

import static org.assertj.core.api.Assertions.assertThat;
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
import com.anafitlab.backend.support.NotificationRows;
import com.anafitlab.backend.support.TestFixtures;
import com.jayway.jsonpath.JsonPath;

class ClientPlanAssignTest extends IntegrationTestBase {

	private static final String BENCH = "e0000000-0000-4000-8000-000000000001";

	private static final String PLANS = "/api/v1/coach/workout-plans";

	private static final String LIBRARY = "/api/v1/coach/workouts";

	@Autowired
	NotificationRows notifications;

	@Autowired
	MockMvc mockMvc;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	MutableClock clock;

	@Autowired
	JdbcTemplate jdbc;

	private AppUser coach(String email) {
		return fixtures.user(Role.COACH, UserStatus.ACTIVE, email);
	}

	private AppUser client(AppUser coach, String email, RelationshipStatus status) {
		AppUser client = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, email, "Ana", "Pop");
		fixtures.link(coach, client, status);
		return client;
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

	private static String body(String name, int reps) {
		return "{\"name\":\"" + name + "\",\"exercises\":[{\"exerciseId\":\"" + BENCH
				+ "\",\"supersetGroup\":null,\"sets\":[{\"setType\":\"WORKING\",\"reps\":" + reps
				+ "},{\"setType\":\"WORKING\",\"reps\":" + reps + "}]},{\"exerciseId\":\"" + BENCH
				+ "\",\"supersetGroup\":null,\"sets\":[{\"setType\":\"WORKING\",\"reps\":" + reps + "}]}]}";
	}

	private String id(ResultActions result) throws Exception {
		return JsonPath.read(result.andReturn().getResponse().getContentAsString(), "$.id");
	}

	private String library(AppUser coach, String name) throws Exception {
		return id(send(coach, HttpMethod.POST, LIBRARY, body(name, 10)).andExpect(status().isCreated()));
	}

	private String template(AppUser coach, String name, int weeks) throws Exception {
		String plan = id(send(coach, HttpMethod.POST, PLANS, "{\"name\":\"" + name + "\",\"description\":\"D\"}")
			.andExpect(status().isCreated()));
		for (int i = 1; i < weeks; i++) {
			send(coach, HttpMethod.POST, PLANS + "/" + plan + "/weeks", null).andExpect(status().isOk());
		}
		return plan;
	}

	private void addTo(AppUser coach, String plan, String lib, int day) throws Exception {
		send(coach, HttpMethod.POST, PLANS + "/" + plan + "/workouts",
				"{\"libraryWorkoutId\":\"" + lib + "\",\"dayIndex\":" + day + "}")
			.andExpect(status().isCreated());
	}

	private static String assignBody(AppUser client, String start) {
		return "{\"clientId\":\"" + client.getId() + "\",\"startDate\":\"" + start + "\"}";
	}

	private ResultActions assign(AppUser coach, String template, AppUser client, String start) throws Exception {
		return send(coach, HttpMethod.POST, PLANS + "/" + template + "/assign", assignBody(client, start));
	}

	@Test
	void assignCreatesDatedCopy() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client(coach, "k@x.test", RelationshipStatus.ACTIVE);
		String template = template(coach, "Plan", 2);
		addTo(coach, template, library(coach, "A"), 0);
		addTo(coach, template, library(coach, "B"), 9);

		assign(coach, template, client, "2026-11-16").andExpect(status().isCreated())
			.andExpect(jsonPath("$.name").value("Plan"))
			.andExpect(jsonPath("$.weeks").value(2))
			.andExpect(jsonPath("$.clientId").value(client.getId().toString()))
			.andExpect(jsonPath("$.startDate").value("2026-11-16"))
			.andExpect(jsonPath("$.endDate").value("2026-11-29"))
			.andExpect(jsonPath("$.status").value("ACTIVE"))
			.andExpect(jsonPath("$.sourceTemplateId").value(template))
			.andExpect(jsonPath("$.relationshipStatus").value("ACTIVE"))
			.andExpect(jsonPath("$.workouts", hasSize(2)))
			.andExpect(jsonPath("$.workouts[0].scheduledDate").value("2026-11-16"))
			.andExpect(jsonPath("$.workouts[0].status").value("PLANNED"))
			.andExpect(jsonPath("$.workouts[1].scheduledDate").value("2026-11-25"))
			.andExpect(jsonPath("$.workouts[1].status").value("PLANNED"));

		send(coach, HttpMethod.GET, "/api/v1/coach/calendar?from=2026-11-16&to=2026-11-29", null)
			.andExpect(status().isOk())
			.andExpect(jsonPath("$", hasSize(2)))
			.andExpect(jsonPath("$[0].date").value("2026-11-16"))
			.andExpect(jsonPath("$[1].date").value("2026-11-25"));
	}

	@Test
	void assignLeavesTemplateUnchanged() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client(coach, "k@x.test", RelationshipStatus.ACTIVE);
		String template = template(coach, "Plan", 1);
		addTo(coach, template, library(coach, "A"), 0);
		String copy = id(assign(coach, template, client, "2026-11-16").andExpect(status().isCreated()));
		String copyWorkout = JsonPath.read(send(coach, HttpMethod.GET, PLANS + "/" + copy, null).andReturn()
			.getResponse().getContentAsString(), "$.workouts[0].id");

		send(coach, HttpMethod.PUT, PLANS + "/" + copy + "/workouts/" + copyWorkout, body("Edited", 5))
			.andExpect(status().isOk());

		String templateJson = send(coach, HttpMethod.GET, PLANS + "/" + template, null).andExpect(status().isOk())
			.andExpect(jsonPath("$.clientId").doesNotExist())
			.andExpect(jsonPath("$.startDate").doesNotExist())
			.andExpect(jsonPath("$.status").doesNotExist())
			.andExpect(jsonPath("$.workouts[0].scheduledDate").doesNotExist())
			.andReturn().getResponse().getContentAsString();
		assertEquals("A", JsonPath.read(templateJson, "$.workouts[0].name"));
		String templateWorkout = JsonPath.read(templateJson, "$.workouts[0].id");
		send(coach, HttpMethod.GET, PLANS + "/" + template + "/workouts/" + templateWorkout, null)
			.andExpect(status().isOk())
			.andExpect(jsonPath("$.name").value("A"))
			.andExpect(jsonPath("$.exercises[0].sets[0].reps").value(10));
	}

	private String firstWorkoutOf(AppUser coach, String plan) throws Exception {
		return JsonPath.read(send(coach, HttpMethod.GET, PLANS + "/" + plan, null).andReturn().getResponse()
			.getContentAsString(), "$.workouts[0].id");
	}

	@Test
	void templateEditsDoNotReachClientPlans() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser a = client(coach, "a@x.test", RelationshipStatus.ACTIVE);
		AppUser b = client(coach, "b@x.test", RelationshipStatus.ACTIVE);
		String template = template(coach, "Plan", 1);
		addTo(coach, template, library(coach, "A"), 0);
		String planA = id(assign(coach, template, a, "2026-11-16").andExpect(status().isCreated()));
		String planB = id(assign(coach, template, b, "2026-11-16").andExpect(status().isCreated()));

		String templateWorkout = firstWorkoutOf(coach, template);
		send(coach, HttpMethod.PUT, PLANS + "/" + template + "/workouts/" + templateWorkout, body("Edited", 5))
			.andExpect(status().isOk());
		addTo(coach, template, library(coach, "Extra"), 3);
		send(coach, HttpMethod.PUT, PLANS + "/" + template, "{\"name\":\"Renamed\",\"description\":\"X\"}")
			.andExpect(status().isOk());

		for (String plan : List.of(planA, planB)) {
			send(coach, HttpMethod.GET, PLANS + "/" + plan, null).andExpect(status().isOk())
				.andExpect(jsonPath("$.name").value("Plan"))
				.andExpect(jsonPath("$.workouts", hasSize(1)))
				.andExpect(jsonPath("$.workouts[0].name").value("A"));
			send(coach, HttpMethod.GET, PLANS + "/" + plan + "/workouts/" + firstWorkoutOf(coach, plan), null)
				.andExpect(jsonPath("$.exercises[0].sets[0].reps").value(10));
		}

		send(coach, HttpMethod.PUT, PLANS + "/" + planA + "/workouts/" + firstWorkoutOf(coach, planA),
				body("OnlyA", 7))
			.andExpect(status().isOk());
		send(coach, HttpMethod.GET, PLANS + "/" + planB + "/workouts/" + firstWorkoutOf(coach, planB), null)
			.andExpect(jsonPath("$.name").value("A"))
			.andExpect(jsonPath("$.exercises[0].sets[0].reps").value(10));
	}

	@Test
	void assignKeepsDayOrder() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client(coach, "k@x.test", RelationshipStatus.ACTIVE);
		String template = template(coach, "Plan", 1);
		addTo(coach, template, library(coach, "First"), 2);
		addTo(coach, template, library(coach, "Second"), 2);
		addTo(coach, template, library(coach, "Third"), 2);
		String response = assign(coach, template, client, "2026-11-16").andExpect(status().isCreated()).andReturn()
			.getResponse().getContentAsString();
		List<String> names = JsonPath.read(response, "$.workouts[*].name");
		assertEquals(List.of("First", "Second", "Third"), names);
		String copy = JsonPath.read(response, "$.id");
		List<String> again = JsonPath.read(send(coach, HttpMethod.GET, PLANS + "/" + copy, null).andReturn()
			.getResponse().getContentAsString(), "$.workouts[*].name");
		assertEquals(List.of("First", "Second", "Third"), again);
	}

	@Test
	void assignRequiresMonday() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client(coach, "k@x.test", RelationshipStatus.ACTIVE);
		String template = template(coach, "Plan", 1);
		assign(coach, template, client, "2026-11-17").andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[0].field").value("startDate"))
			.andExpect(jsonPath("$.errors[0].code").value("NOT_MONDAY"));
		send(coach, HttpMethod.POST, PLANS + "/" + template + "/assign", "{\"startDate\":\"2026-11-16\"}")
			.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[0].field").value("clientId"))
			.andExpect(jsonPath("$.errors[0].code").value("REQUIRED"));
		send(coach, HttpMethod.POST, PLANS + "/" + template + "/assign",
				"{\"clientId\":\"" + client.getId() + "\"}")
			.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[0].field").value("startDate"))
			.andExpect(jsonPath("$.errors[0].code").value("REQUIRED"));
	}

	@Test
	void assignOnlyTemplates() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client(coach, "k@x.test", RelationshipStatus.ACTIVE);
		String template = template(coach, "Plan", 1);
		String copy = id(assign(coach, template, client, "2026-11-16").andExpect(status().isCreated()));
		assign(coach, copy, client, "2026-11-23").andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("PLAN_NOT_TEMPLATE"));
		send(coach, HttpMethod.POST, PLANS + "/" + copy + "/duplicate", null).andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("PLAN_NOT_TEMPLATE"));
	}

	@Test
	void assignNeedsActiveClient() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser other = coach("o@x.test");
		String template = template(coach, "Plan", 1);
		for (RelationshipStatus status : List.of(RelationshipStatus.PAUSED, RelationshipStatus.ENDED)) {
			AppUser client = client(coach, status.name().toLowerCase() + "@x.test", status);
			assign(coach, template, client, "2026-11-16").andExpect(status().isNotFound())
				.andExpect(jsonPath("$.code").value("CLIENT_NOT_FOUND"));
		}
		AppUser foreign = client(other, "f@x.test", RelationshipStatus.ACTIVE);
		assign(coach, template, foreign, "2026-11-16").andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("CLIENT_NOT_FOUND"));

		AppUser mine = client(coach, "m@x.test", RelationshipStatus.ACTIVE);
		String foreignTemplate = template(other, "Theirs", 1);
		assign(coach, foreignTemplate, mine, "2026-11-16").andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("WORKOUT_PLAN_NOT_FOUND"));
	}

	@Test
	void emptyTemplateCanBeAssigned() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client(coach, "k@x.test", RelationshipStatus.ACTIVE);
		String template = template(coach, "Plan", 3);
		assign(coach, template, client, "2026-11-16").andExpect(status().isCreated())
			.andExpect(jsonPath("$.endDate").value("2026-12-06"))
			.andExpect(jsonPath("$.workouts", hasSize(0)));
	}

	@Test
	void clientPlanReadAccess() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client(coach, "k@x.test", RelationshipStatus.ACTIVE);
		String template = template(coach, "Plan", 1);
		addTo(coach, template, library(coach, "A"), 0);
		String response = assign(coach, template, client, "2026-11-16").andExpect(status().isCreated()).andReturn()
			.getResponse().getContentAsString();
		String plan = JsonPath.read(response, "$.id");
		String workout = JsonPath.read(response, "$.workouts[0].id");

		jdbc.update("UPDATE coach_client SET status = 'PAUSED' WHERE client_id = ?", client.getId());
		send(coach, HttpMethod.GET, PLANS + "/" + plan, null).andExpect(status().isOk())
			.andExpect(jsonPath("$.relationshipStatus").value("PAUSED"));
		send(coach, HttpMethod.GET, PLANS + "/" + plan + "/workouts/" + workout, null).andExpect(status().isOk());

		send(client, HttpMethod.GET, PLANS + "/" + plan, null).andExpect(status().isForbidden());
		send(client, HttpMethod.GET, PLANS + "/" + plan + "/workouts/" + workout, null)
			.andExpect(status().isForbidden());
	}

	@Test
	void assignNotifiesClientOnce() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client(coach, "k@x.test", RelationshipStatus.ACTIVE);
		String template = template(coach, "Plan", 2);
		addTo(coach, template, library(coach, "A"), 0);
		addTo(coach, template, library(coach, "B"), 2);
		addTo(coach, template, library(coach, "C"), 9);

		String planId = id(assign(coach, template, client, "2026-11-16").andExpect(status().isCreated()));

		assertThat(notifications.forUser(client.getId())).singleElement().satisfies(row -> {
			assertThat(row.get("type")).isEqualTo("WORKOUT_ASSIGNED");
			assertThat(row.get("related_user_id")).isEqualTo(coach.getId());
			assertThat(row.get("payload")).isEqualTo(
					Map.of("kind", "PLAN", "planId", planId, "planName", "Plan", "startDate", "2026-11-16"));
		});
		assertThat(notifications.forUser(coach.getId())).isEmpty();
	}

}
