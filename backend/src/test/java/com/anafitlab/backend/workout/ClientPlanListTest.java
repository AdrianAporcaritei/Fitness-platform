package com.anafitlab.backend.workout;

import static org.hamcrest.Matchers.hasSize;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Duration;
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
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.MutableClock;
import com.anafitlab.backend.support.TestFixtures;
import com.jayway.jsonpath.JsonPath;

class ClientPlanListTest extends IntegrationTestBase {

	private static final String BENCH = "e0000000-0000-4000-8000-000000000001";

	private static final String PLANS = "/api/v1/coach/workout-plans";

	private static final String LIBRARY = "/api/v1/coach/workouts";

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
		return client(coach, email, "Ana", status);
	}

	private AppUser client(AppUser coach, String email, String first, RelationshipStatus status) {
		AppUser client = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, email, first, "Pop");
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
	void listSeparatesTemplatesAndClientPlans() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client(coach, "k@x.test", RelationshipStatus.ACTIVE);
		String template = template(coach, "Tpl", 2);
		assign(coach, template, client, "2026-11-16").andExpect(status().isCreated());

		for (String url : List.of(PLANS, PLANS + "?kind=TEMPLATE")) {
			send(coach, HttpMethod.GET, url, null).andExpect(status().isOk())
				.andExpect(jsonPath("$.items", hasSize(1)))
				.andExpect(jsonPath("$.items[0].id").value(template))
				.andExpect(jsonPath("$.items[0].clientId").doesNotExist());
		}
		send(coach, HttpMethod.GET, PLANS + "?kind=CLIENT", null).andExpect(status().isOk())
			.andExpect(jsonPath("$.items", hasSize(1)))
			.andExpect(jsonPath("$.totalItems").value(1))
			.andExpect(jsonPath("$.items[0].name").value("Tpl"))
			.andExpect(jsonPath("$.items[0].clientId").value(client.getId().toString()))
			.andExpect(jsonPath("$.items[0].clientFirstName").value("Ana"))
			.andExpect(jsonPath("$.items[0].clientLastName").value("Pop"))
			.andExpect(jsonPath("$.items[0].startDate").value("2026-11-16"))
			.andExpect(jsonPath("$.items[0].endDate").value("2026-11-29"))
			.andExpect(jsonPath("$.items[0].status").value("ACTIVE"))
			.andExpect(jsonPath("$.items[0].sourceTemplateId").value(template))
			.andExpect(jsonPath("$.items[0].relationshipStatus").value("ACTIVE"));
	}

	@Test
	void listFiltersByClient() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser ana = client(coach, "a@x.test", "Ana", RelationshipStatus.ACTIVE);
		AppUser bob = client(coach, "b@x.test", "Bob", RelationshipStatus.ACTIVE);
		String template = template(coach, "Tpl", 1);
		assign(coach, template, ana, "2026-11-16").andExpect(status().isCreated());
		assign(coach, template, ana, "2026-11-23").andExpect(status().isCreated());
		assign(coach, template, bob, "2026-11-16").andExpect(status().isCreated());
		jdbc.update("UPDATE coach_client SET status = 'PAUSED' WHERE client_id = ?", bob.getId());

		send(coach, HttpMethod.GET, PLANS + "?kind=CLIENT", null).andExpect(jsonPath("$.items", hasSize(3)));
		send(coach, HttpMethod.GET, PLANS + "?kind=CLIENT&clientId=" + ana.getId(), null)
			.andExpect(jsonPath("$.items", hasSize(2)));
		send(coach, HttpMethod.GET, PLANS + "?kind=CLIENT&clientId=" + bob.getId(), null)
			.andExpect(jsonPath("$.items", hasSize(1)))
			.andExpect(jsonPath("$.items[0].relationshipStatus").value("PAUSED"));
		send(coach, HttpMethod.GET, PLANS + "?kind=TEMPLATE&clientId=" + bob.getId(), null)
			.andExpect(jsonPath("$.items", hasSize(1)))
			.andExpect(jsonPath("$.items[0].id").value(template));
	}

	@Test
	void clientPlansNewestStartFirst() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client(coach, "k@x.test", RelationshipStatus.ACTIVE);
		String template = template(coach, "Tpl", 1);
		assign(coach, template, client, "2026-11-16").andExpect(status().isCreated());
		assign(coach, template, client, "2026-12-07").andExpect(status().isCreated());

		send(coach, HttpMethod.GET, PLANS + "?kind=CLIENT", null)
			.andExpect(jsonPath("$.items[0].startDate").value("2026-12-07"))
			.andExpect(jsonPath("$.items[1].startDate").value("2026-11-16"));
	}

	@Test
	void endedRelationshipHidesClientPlan() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client(coach, "k@x.test", RelationshipStatus.ACTIVE);
		String template = template(coach, "Tpl", 1);
		addTo(coach, template, library(coach, "A"), 0);
		String plan = id(assign(coach, template, client, "2026-11-16").andExpect(status().isCreated()));
		String cal = "/api/v1/coach/calendar?from=2026-11-16&to=2026-11-22";
		send(coach, HttpMethod.GET, cal, null).andExpect(jsonPath("$", hasSize(1)));

		jdbc.update("UPDATE coach_client SET status = 'ENDED' WHERE client_id = ?", client.getId());

		send(coach, HttpMethod.GET, PLANS + "?kind=CLIENT", null).andExpect(status().isOk())
			.andExpect(jsonPath("$.items", hasSize(0)))
			.andExpect(jsonPath("$.totalItems").value(0));
		send(coach, HttpMethod.GET, PLANS + "/" + plan, null).andExpect(status().isNotFound());
		send(coach, HttpMethod.GET, cal, null).andExpect(status().isOk()).andExpect(jsonPath("$", hasSize(0)));
	}

}
