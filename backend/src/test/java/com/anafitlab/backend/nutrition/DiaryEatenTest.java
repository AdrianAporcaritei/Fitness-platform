package com.anafitlab.backend.nutrition;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.nutrition.entity.Food;
import com.anafitlab.backend.nutrition.entity.FoodSource;
import com.anafitlab.backend.nutrition.repository.FoodRepository;
import com.anafitlab.backend.nutrition.service.DiaryEatenService;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.MutableClock;
import com.anafitlab.backend.support.TestFixtures;

import tools.jackson.databind.ObjectMapper;

/** Ticking a planned meal as eaten. */
class DiaryEatenTest extends IntegrationTestBase {

	/** The client (Europe/Bucharest) is on Wednesday 2026-11-18 at this instant. */
	private static final Instant NOW = Instant.parse("2026-11-18T09:00:00Z");

	@Autowired
	MockMvc mockMvc;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	FoodRepository foods;

	@Autowired
	JdbcTemplate jdbc;

	@Autowired
	ObjectMapper json;

	@Autowired
	MutableClock clock;

	@Autowired
	DiaryEatenService eatenService;

	private AppUser coach;

	private AppUser client;

	private String template;

	private String plan;

	@BeforeEach
	void setUp() throws Exception {
		// Assigning needs a start date that is not in the past, so the plan is built on its first day.
		clock.set(Instant.parse("2026-11-10T09:00:00Z"));
		coach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach@x.test");
		client = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "client@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		Food f = new Food();
		f.setOwnerId(coach.getId());
		f.setSource(FoodSource.COACH);
		f.setName("Rice");
		f.setKcal100g(new BigDecimal("100.0"));
		f.setProtein100g(new BigDecimal("10.0"));
		f.setCarbs100g(new BigDecimal("20.0"));
		f.setFat100g(new BigDecimal("5.0"));
		f = foods.saveAndFlush(f);
		template = body(mockMvc.perform(auth(post("/api/v1/meal-plans"), coach).contentType(MediaType.APPLICATION_JSON)
			.content("{\"name\":\"Cut\",\"description\":null,\"cycleDays\":1}")).andExpect(status().isCreated()), "id");
		mockMvc
			.perform(auth(put("/api/v1/meal-plans/" + template + "/days/0"), coach)
				.contentType(MediaType.APPLICATION_JSON)
				.content("{\"notes\":null,\"meals\":[{\"mealType\":\"LUNCH\",\"items\":[{\"kind\":\"FOOD\",\"foodId\":\""
						+ f.getId() + "\",\"quantityG\":150}]}]}"))
			.andExpect(status().isOk());
		// Starts 2026-11-10 so that days 0..9 cover the window (11-11 .. 11-18) and a day outside it on each side (11-10, 11-19).
		plan = body(mockMvc
			.perform(auth(post("/api/v1/meal-plans/" + template + "/assign"), coach)
				.contentType(MediaType.APPLICATION_JSON)
				.content("{\"clientId\":\"" + client.getId() + "\",\"startDate\":\"2026-11-10\",\"lengthDays\":10}"))
			.andExpect(status().isCreated()), "id");
		clock.set(NOW);
	}

	// ---- helpers

	private String body(ResultActions result, String field) throws Exception {
		return json.readTree(result.andReturn().getResponse().getContentAsString()).get(field).asString();
	}

	private MockHttpServletRequestBuilder auth(MockHttpServletRequestBuilder b, AppUser actor) {
		return b.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor));
	}

	private static void assertCode(ResultActions result, int status, String code) throws Exception {
		result.andExpect(status().is(status)).andExpect(jsonPath("$.code").value(code));
	}

	private UUID mealOn(int dayIndex) {
		return jdbc.queryForObject("""
				SELECT m.id FROM meal m JOIN meal_plan_day d ON d.id = m.meal_plan_day_id
				WHERE d.meal_plan_id = ?::uuid AND d.day_index = ?""", UUID.class, plan, dayIndex);
	}

	private ResultActions eaten(AppUser actor, String date, Object mealId, String body) throws Exception {
		return mockMvc.perform(auth(put("/api/v1/clients/" + client.getId() + "/meal-days/" + date + "/meals/"
				+ mealId + "/eaten"), actor).contentType(MediaType.APPLICATION_JSON).content(body));
	}

	private ResultActions tick(String date, int dayIndex, boolean value) throws Exception {
		return eaten(client, date, mealOn(dayIndex), "{\"eaten\":" + value + "}");
	}

	private Instant eatenAt(UUID meal) {
		return jdbc.queryForObject("SELECT eaten_at FROM meal WHERE id = ?", Instant.class, meal);
	}

	// ---- tests

	@Test
	void tickAndUntick() throws Exception {
		tick("2026-11-18", 8, true).andExpect(status().isOk())
			.andExpect(jsonPath("$.mealDay.meals[0].eatenAt").value("2026-11-18T09:00:00Z"))
			.andExpect(jsonPath("$.totals.eaten.kcal").value(150.0));
		assertThat(eatenAt(mealOn(8))).isEqualTo(NOW);
		tick("2026-11-18", 8, false).andExpect(status().isOk())
			.andExpect(jsonPath("$.mealDay.meals[0].eatenAt").value(nullValue()))
			.andExpect(jsonPath("$.totals.eaten.kcal").value(0.0));
		assertThat(eatenAt(mealOn(8))).isNull();
	}

	@Test
	void tickIsIdempotent() throws Exception {
		tick("2026-11-18", 8, true).andExpect(status().isOk());
		clock.set(NOW.plusSeconds(3600));
		tick("2026-11-18", 8, true).andExpect(status().isOk())
			.andExpect(jsonPath("$.mealDay.meals[0].eatenAt").value("2026-11-18T09:00:00Z"));
		assertThat(eatenAt(mealOn(8))).isEqualTo(NOW);
	}

	@Test
	void mealOfOtherDateClientOrTemplate404() throws Exception {
		// Right meal, wrong date.
		assertCode(eaten(client, "2026-11-17", mealOn(8), "{\"eaten\":true}"), 404, "MEAL_NOT_FOUND");
		// Unknown meal.
		assertCode(eaten(client, "2026-11-18", UUID.randomUUID(), "{\"eaten\":true}"), 404, "MEAL_NOT_FOUND");
		// A template meal.
		UUID templateMeal = jdbc.queryForObject("""
				SELECT m.id FROM meal m JOIN meal_plan_day d ON d.id = m.meal_plan_day_id
				WHERE d.meal_plan_id = ?::uuid""", UUID.class, template);
		assertCode(eaten(client, "2026-11-18", templateMeal, "{\"eaten\":true}"), 404, "MEAL_NOT_FOUND");
		// Another client's meal.
		AppUser other = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "other@x.test");
		assertCode(mockMvc.perform(auth(put("/api/v1/clients/" + other.getId() + "/meal-days/2026-11-18/meals/"
				+ mealOn(8) + "/eaten"), other).contentType(MediaType.APPLICATION_JSON).content("{\"eaten\":true}")),
				404, "MEAL_NOT_FOUND");
		assertThat(eatenAt(mealOn(8))).isNull();
	}

	@Test
	void tickNeedsActiveRelationship() throws Exception {
		jdbc.update("UPDATE coach_client SET status = 'PAUSED' WHERE client_id = ?", client.getId());
		assertCode(tick("2026-11-18", 8, true), 409, "RELATIONSHIP_NOT_ACTIVE");
		jdbc.update("UPDATE coach_client SET status = 'ENDED', ended_at = now() WHERE client_id = ?",
				client.getId());
		assertCode(tick("2026-11-18", 8, true), 409, "RELATIONSHIP_NOT_ACTIVE");
		assertThat(eatenAt(mealOn(8))).isNull();
	}

	@Test
	void tickWorksSevenDaysBack() throws Exception {
		// 11-11 is outside the 6b client edit window (yesterday on) but inside the diary window.
		tick("2026-11-11", 1, true).andExpect(status().isOk())
			.andExpect(jsonPath("$.mealDay.meals[0].eatenAt").value("2026-11-18T09:00:00Z"));
	}

	@Test
	void tickOutsideWindow409() throws Exception {
		assertCode(tick("2026-11-10", 0, true), 409, "DAY_NOT_LOGGABLE");
		assertCode(tick("2026-11-19", 9, true), 409, "DAY_NOT_LOGGABLE");
	}

	@Test
	void eatenFollowsLaterEdit() throws Exception {
		tick("2026-11-18", 8, true).andExpect(jsonPath("$.totals.eaten.kcal").value(150.0));
		UUID item = jdbc.queryForObject("SELECT id FROM meal_item WHERE meal_id = ?", UUID.class, mealOn(8));
		mockMvc
			.perform(auth(patch("/api/v1/clients/" + client.getId() + "/meal-items/" + item), client)
				.contentType(MediaType.APPLICATION_JSON)
				.content("{\"quantityG\":200}"))
			.andExpect(status().isOk());
		mockMvc.perform(auth(get("/api/v1/clients/" + client.getId() + "/diary/2026-11-18"), client))
			.andExpect(status().isOk())
			.andExpect(jsonPath("$.totals.eaten.kcal").value(200.0));
	}

	@Test
	void removedItemsNotCounted() throws Exception {
		tick("2026-11-18", 8, true);
		UUID item = jdbc.queryForObject("SELECT id FROM meal_item WHERE meal_id = ?", UUID.class, mealOn(8));
		mockMvc
			.perform(auth(patch("/api/v1/clients/" + client.getId() + "/meal-items/" + item), client)
				.contentType(MediaType.APPLICATION_JSON)
				.content("{\"removed\":true}"))
			.andExpect(status().isOk());
		mockMvc.perform(auth(get("/api/v1/clients/" + client.getId() + "/diary/2026-11-18"), client))
			.andExpect(status().isOk())
			.andExpect(jsonPath("$.totals.eaten.kcal").value(0.0));
	}

	@Test
	void coachTick403() throws Exception {
		assertCode(eaten(coach, "2026-11-18", mealOn(8), "{\"eaten\":true}"), 403, "FORBIDDEN");
		AppUser admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "admin@x.test");
		assertCode(eaten(admin, "2026-11-18", mealOn(8), "{\"eaten\":true}"), 403, "FORBIDDEN");
		assertThat(eatenAt(mealOn(8))).isNull();
	}

	@Test
	void serviceRefusesActiveCoachDirectly() {
		CurrentUser caller = new CurrentUser(coach.getId(), Role.COACH);
		assertThatThrownBy(() -> eatenService.set(caller, client.getId(), java.time.LocalDate.parse("2026-11-18"),
				mealOn(8), true, "en")).isInstanceOfSatisfying(ApiException.class, e -> {
					assertThat(e.status()).isEqualTo(HttpStatus.NOT_FOUND);
					assertThat(e.code()).isEqualTo("CLIENT_NOT_FOUND");
				});
		assertThat(eatenAt(mealOn(8))).isNull();
	}

	@Test
	void missingEaten400() throws Exception {
		eaten(client, "2026-11-18", mealOn(8), "{}").andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("VALIDATION_FAILED"));
	}

}
