package com.anafitlab.backend.nutrition;

import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.not;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.atomic.AtomicInteger;

import javax.sql.DataSource;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.nutrition.entity.Food;
import com.anafitlab.backend.nutrition.entity.FoodSource;
import com.anafitlab.backend.nutrition.repository.FoodRepository;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.RowLockRace;
import com.anafitlab.backend.support.TestFixtures;

import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;

class MealPlanTemplatesTest extends IntegrationTestBase {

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
	DataSource dataSource;

	// ---- helpers

	private AppUser coach(String email) {
		return fixtures.user(Role.COACH, UserStatus.ACTIVE, email);
	}

	private Food food(AppUser owner, String name, String kcal, String protein, String carbs, String fat, String fibre) {
		Food f = new Food();
		f.setOwnerId(owner.getId());
		f.setSource(owner.getRole() == Role.COACH ? FoodSource.COACH : FoodSource.CLIENT);
		f.setName(name);
		f.setKcal100g(new BigDecimal(kcal));
		f.setProtein100g(new BigDecimal(protein));
		f.setCarbs100g(new BigDecimal(carbs));
		f.setFat100g(new BigDecimal(fat));
		f.setFibre100g(fibre == null ? null : new BigDecimal(fibre));
		return foods.saveAndFlush(f);
	}

	private Food oats(AppUser owner) {
		return food(owner, "Oats", "389.0", "16.9", "66.3", "6.9", "10.6");
	}

	private Food plain(AppUser owner, String name) {
		return food(owner, name, "100.0", "10.0", "10.0", "1.0", null);
	}

	private UUID libraryId(String name) {
		return jdbc.queryForObject("SELECT id FROM food WHERE source = 'SYSTEM' AND name = ?", UUID.class, name);
	}

	private MockHttpServletRequestBuilder auth(MockHttpServletRequestBuilder b, AppUser actor, String lang) {
		b.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor));
		if (lang != null) {
			b.header(HttpHeaders.ACCEPT_LANGUAGE, lang);
		}
		return b;
	}

	private ResultActions createPlan(AppUser actor, String body) throws Exception {
		return mockMvc.perform(auth(post("/api/v1/meal-plans"), actor, null).contentType(MediaType.APPLICATION_JSON)
			.content(body));
	}

	private String planId(AppUser actor, int cycleDays) throws Exception {
		String response = createPlan(actor, "{\"name\":\"Plan\",\"cycleDays\":" + cycleDays + "}")
			.andExpect(status().isCreated())
			.andReturn()
			.getResponse()
			.getContentAsString();
		return json.readTree(response).get("id").asString();
	}

	private ResultActions readPlan(AppUser actor, Object id, String lang) throws Exception {
		return mockMvc.perform(auth(get("/api/v1/meal-plans/" + id), actor, lang));
	}

	private ResultActions saveDay(AppUser actor, Object id, int dayIndex, String body) throws Exception {
		return saveDay(actor, id, dayIndex, body, null);
	}

	private ResultActions saveDay(AppUser actor, Object id, int dayIndex, String body, String lang) throws Exception {
		return mockMvc.perform(auth(put("/api/v1/meal-plans/" + id + "/days/" + dayIndex), actor, lang)
			.contentType(MediaType.APPLICATION_JSON)
			.content(body));
	}

	private static String day(String... meals) {
		return "{\"meals\":[" + String.join(",", meals) + "]}";
	}

	private static String meal(String type, String... items) {
		return "{\"mealType\":\"" + type + "\",\"items\":[" + String.join(",", items) + "]}";
	}

	private static String grams(Object foodId, String g) {
		return "{\"kind\":\"FOOD\",\"foodId\":\"" + foodId + "\",\"quantityG\":" + g + "}";
	}

	private static String portions(Object foodId, String n) {
		return "{\"kind\":\"FOOD\",\"foodId\":\"" + foodId + "\",\"portionCount\":" + n + "}";
	}

	private static String recipe(Object recipeId, String servings) {
		return "{\"kind\":\"RECIPE\",\"recipeId\":\"" + recipeId + "\",\"servings\":" + servings + "}";
	}

	private String createRecipe(AppUser coach, int servings, String... ingredients) throws Exception {
		String response = mockMvc
			.perform(auth(post("/api/v1/recipes"), coach, null).contentType(MediaType.APPLICATION_JSON)
				.content(recipeBody(servings, ingredients)))
			.andExpect(status().isCreated())
			.andReturn()
			.getResponse()
			.getContentAsString();
		return json.readTree(response).get("id").asString();
	}

	private static String recipeBody(int servings, String... ingredients) {
		return "{\"title\":\"Porridge\",\"servings\":" + servings + ",\"visibility\":\"PRIVATE\",\"ingredients\":["
				+ String.join(",", ingredients) + "]}";
	}

	private static String ingredient(Object foodId, String g) {
		return "{\"foodId\":\"" + foodId + "\",\"quantityG\":" + g + "}";
	}

	private void assertFieldCode(ResultActions result, String field, String code) throws Exception {
		result.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("VALIDATION_FAILED"))
			.andExpect(jsonPath("$.errors[?(@.field=='" + field + "')].code").value(hasItem(code)));
	}

	private String createNamed(AppUser actor, String name, int cycleDays) throws Exception {
		String response = createPlan(actor,
				json.writeValueAsString(java.util.Map.of("name", name, "cycleDays", cycleDays)))
			.andExpect(status().isCreated())
			.andReturn()
			.getResponse()
			.getContentAsString();
		return json.readTree(response).get("id").asString();
	}

	private ResultActions list(AppUser actor, String query) throws Exception {
		return mockMvc.perform(auth(get("/api/v1/meal-plans" + query), actor, null));
	}

	private ResultActions postPlan(AppUser actor, String path) throws Exception {
		return mockMvc.perform(auth(post("/api/v1/meal-plans" + path), actor, null));
	}

	private JsonNode body(ResultActions r) throws Exception {
		return json.readTree(r.andReturn().getResponse().getContentAsString());
	}

	/** A 2-day template: day 0 has a food and a recipe item, day 1 a food item. */
	private String filledPlan(AppUser coach) throws Exception {
		Food oats = oats(coach);
		Food milk = plain(coach, "Milk");
		String recipeId = createRecipe(coach, 2, ingredient(oats.getId(), "80"), ingredient(milk.getId(), "200"));
		String id = createNamed(coach, "Cut", 2);
		saveDay(coach, id, 0, "{\"notes\":\"n0\",\"meals\":[" + meal("BREAKFAST", grams(oats.getId(), "50"),
				recipe(recipeId, "1.5")) + "]}").andExpect(status().isOk());
		saveDay(coach, id, 1, "{\"notes\":\"n1\",\"meals\":[" + meal("LUNCH", grams(milk.getId(), "200")) + "]}")
			.andExpect(status().isOk());
		return id;
	}

	// ---- list

	@Test
	void listsOwnTemplatesOnly() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser other = coach("o@x.test");
		createNamed(coach, "Mine", 3);
		createNamed(other, "Theirs", 3);
		list(coach, "").andExpect(status().isOk())
			.andExpect(jsonPath("$.items", hasSize(1)))
			.andExpect(jsonPath("$.items[0].name").value("Mine"))
			.andExpect(jsonPath("$.items[0].cycleDays").value(3))
			.andExpect(jsonPath("$.totalItems").value(1))
			.andExpect(jsonPath("$.totalPages").value(1));
	}

	@Test
	void searchNameCaseAndDiacriticInsensitive() throws Exception {
		AppUser coach = coach("c@x.test");
		createNamed(coach, "Slăbire 1800", 3);
		createNamed(coach, "Masa", 3);
		list(coach, "?q=SLABIRE").andExpect(jsonPath("$.items", hasSize(1)))
			.andExpect(jsonPath("$.items[0].name").value("Slăbire 1800"));
	}

	@Test
	void orderNewestFirstWithoutQuery() throws Exception {
		AppUser coach = coach("c@x.test");
		createNamed(coach, "alpha", 1);
		createNamed(coach, "Zeta", 1);
		list(coach, "").andExpect(jsonPath("$.items[0].name").value("Zeta"))
			.andExpect(jsonPath("$.items[1].name").value("alpha"));
	}

	@Test
	void orderByNameWithQuery() throws Exception {
		AppUser coach = coach("c@x.test");
		createNamed(coach, "alpha plan", 1);
		createNamed(coach, "Zeta plan", 1);
		list(coach, "?q=plan").andExpect(jsonPath("$.items[0].name").value("alpha plan"))
			.andExpect(jsonPath("$.items[1].name").value("Zeta plan"));
	}

	@Test
	void pagination() throws Exception {
		AppUser coach = coach("c@x.test");
		for (int i = 0; i < 3; i++) {
			createNamed(coach, "P" + i, 1);
		}
		list(coach, "?size=2&page=1").andExpect(jsonPath("$.items", hasSize(1)))
			.andExpect(jsonPath("$.page").value(1))
			.andExpect(jsonPath("$.size").value(2))
			.andExpect(jsonPath("$.totalItems").value(3))
			.andExpect(jsonPath("$.totalPages").value(2));
	}

	@Test
	void invalidPagingIs400() throws Exception {
		AppUser coach = coach("c@x.test");
		assertFieldCode(list(coach, "?page=-1"), "page", "MIN");
		assertFieldCode(list(coach, "?size=0"), "size", "MIN");
		assertFieldCode(list(coach, "?size=101"), "size", "MAX");
		assertFieldCode(list(coach, "?q=" + "a".repeat(101)), "q", "TOO_LONG");
		list(coach, "?size=100&q=" + "a".repeat(100)).andExpect(status().isOk());
	}

	// ---- details and delete

	@Test
	void updateDetails() throws Exception {
		AppUser coach = coach("c@x.test");
		String id = filledPlan(coach);
		String before = body(readPlan(coach, id, null)).get("updatedAt").asString();
		mockMvc.perform(auth(put("/api/v1/meal-plans/" + id), coach, null).contentType(MediaType.APPLICATION_JSON)
			.content("{\"name\":\" Bulk \",\"description\":\"d\"}"))
			.andExpect(status().isOk())
			.andExpect(jsonPath("$.name").value("Bulk"))
			.andExpect(jsonPath("$.description").value("d"))
			.andExpect(jsonPath("$.days[0].notes").value("n0"))
			.andExpect(jsonPath("$.days[1].meals[0].items", hasSize(1)));
		String after = body(readPlan(coach, id, null)).get("updatedAt").asString();
		org.junit.jupiter.api.Assertions.assertTrue(java.time.Instant.parse(after).isAfter(java.time.Instant.parse(before)));
		mockMvc.perform(auth(put("/api/v1/meal-plans/" + id), coach, null).contentType(MediaType.APPLICATION_JSON)
			.content("{\"name\":\" \"}")).andExpect(status().isBadRequest());
	}

	@Test
	void deleteIsHard() throws Exception {
		AppUser coach = coach("c@x.test");
		String id = filledPlan(coach);
		mockMvc.perform(auth(delete("/api/v1/meal-plans/" + id), coach, null)).andExpect(status().isNoContent());
		readPlan(coach, id, null).andExpect(status().isNotFound());
		assertEquals(0, jdbc.queryForObject("SELECT count(*) FROM meal_plan_day", Integer.class));
		assertEquals(0, jdbc.queryForObject("SELECT count(*) FROM meal", Integer.class));
		assertEquals(0, jdbc.queryForObject("SELECT count(*) FROM meal_item", Integer.class));
		assertEquals(0, jdbc.queryForObject("SELECT count(*) FROM meal_item_ingredient", Integer.class));
	}

	// ---- duplicate

	@Test
	void duplicateCopiesEverything() throws Exception {
		AppUser coach = coach("c@x.test");
		String id = filledPlan(coach);
		JsonNode original = body(readPlan(coach, id, null));
		JsonNode copy = body(postPlan(coach, "/" + id + "/duplicate").andExpect(status().isCreated()));
		assertEquals("Cut (copy)", copy.get("name").asString());
		org.junit.jupiter.api.Assertions.assertNotEquals(original.get("id"), copy.get("id"));
		assertEquals(2, copy.get("cycleDays").asInt());
		for (int d = 0; d < 2; d++) {
			JsonNode a = original.get("days").get(d);
			JsonNode b = copy.get("days").get(d);
			assertEquals(a.get("notes"), b.get("notes"));
			assertEquals(a.get("totals"), b.get("totals"));
			assertEquals(a.get("meals").size(), b.get("meals").size());
			for (int m = 0; m < a.get("meals").size(); m++) {
				JsonNode am = a.get("meals").get(m);
				JsonNode bm = b.get("meals").get(m);
				org.junit.jupiter.api.Assertions.assertNotEquals(am.get("id"), bm.get("id"));
				assertEquals(am.get("totals"), bm.get("totals"));
				for (int i = 0; i < am.get("items").size(); i++) {
					JsonNode ai = am.get("items").get(i);
					JsonNode bi = bm.get("items").get(i);
					org.junit.jupiter.api.Assertions.assertNotEquals(ai.get("id"), bi.get("id"));
					assertEquals(ai.get("nutrients"), bi.get("nutrients"));
					assertEquals(ai.get("ingredients").size(), bi.get("ingredients").size());
				}
			}
		}
		assertEquals(2, jdbc.queryForObject("SELECT count(*) FROM meal_plan", Integer.class));
		assertEquals(4, jdbc.queryForObject(
				"SELECT count(*) FROM meal_item_ingredient WHERE source_recipe_ingredient_id IS NOT NULL", Integer.class));
		assertEquals(0, jdbc.queryForObject("SELECT count(*) FROM meal_plan WHERE client_id IS NOT NULL", Integer.class));
	}

	@Test
	void duplicateNameCutTo120() throws Exception {
		AppUser coach = coach("c@x.test");
		String id = createNamed(coach, "x".repeat(120), 1);
		String name = body(postPlan(coach, "/" + id + "/duplicate").andExpect(status().isCreated())).get("name").asString();
		assertEquals(120, name.length());
		org.junit.jupiter.api.Assertions.assertTrue(name.endsWith(" (copy)"));
	}

	@Test
	void duplicateIsIndependent() throws Exception {
		AppUser coach = coach("c@x.test");
		String id = filledPlan(coach);
		String copyId = body(postPlan(coach, "/" + id + "/duplicate")).get("id").asString();
		saveDay(coach, copyId, 0, "{\"notes\":\"changed\",\"meals\":[]}").andExpect(status().isOk());
		readPlan(coach, id, null).andExpect(jsonPath("$.days[0].notes").value("n0"))
			.andExpect(jsonPath("$.days[0].meals", hasSize(1)));
	}

	// ---- days

	@Test
	void addDayAppendsEmpty() throws Exception {
		AppUser coach = coach("c@x.test");
		String id = planId(coach, 3);
		postPlan(coach, "/" + id + "/days").andExpect(status().isOk())
			.andExpect(jsonPath("$.cycleDays").value(4))
			.andExpect(jsonPath("$.days", hasSize(4)))
			.andExpect(jsonPath("$.days[3].dayIndex").value(3))
			.andExpect(jsonPath("$.days[3].meals", hasSize(0)));
	}

	@Test
	void addDayMax14() throws Exception {
		AppUser coach = coach("c@x.test");
		String id = planId(coach, 14);
		postPlan(coach, "/" + id + "/days").andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("MEAL_PLAN_MAX_DAYS"));
	}

	@Test
	void duplicateDayAppendsCopy() throws Exception {
		AppUser coach = coach("c@x.test");
		String id = filledPlan(coach);
		JsonNode plan = body(postPlan(coach, "/" + id + "/days/0/duplicate").andExpect(status().isOk()));
		assertEquals(3, plan.get("cycleDays").asInt());
		assertEquals(3, plan.get("days").size());
		assertEquals(plan.get("days").get(0).get("totals"), plan.get("days").get(2).get("totals"));
		assertEquals("n0", plan.get("days").get(2).get("notes").asString());
		assertEquals(2, plan.get("days").get(2).get("meals").get(0).get("items").size());
		assertEquals(2, plan.get("days").get(2).get("meals").get(0).get("items").get(1).get("ingredients").size());
	}

	@Test
	void duplicateDayMax14() throws Exception {
		AppUser coach = coach("c@x.test");
		String id = planId(coach, 14);
		postPlan(coach, "/" + id + "/days/0/duplicate").andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("MEAL_PLAN_MAX_DAYS"));
	}

	@Test
	void deleteMiddleDayShiftsLaterDays() throws Exception {
		AppUser coach = coach("c@x.test");
		Food oats = oats(coach);
		Food milk = plain(coach, "Milk");
		String recipeId = createRecipe(coach, 2, ingredient(oats.getId(), "80"), ingredient(milk.getId(), "200"));
		String id = planId(coach, 4);
		for (int i = 0; i < 4; i++) {
			String meals = i == 3 ? meal("DINNER", grams(milk.getId(), "250"), recipe(recipeId, "1.5")) : "";
			saveDay(coach, id, i, "{\"notes\":\"note" + i + "\",\"meals\":[" + meals + "]}").andExpect(status().isOk());
		}
		mockMvc.perform(auth(delete("/api/v1/meal-plans/" + id + "/days/1"), coach, null))
			.andExpect(status().isOk())
			.andExpect(jsonPath("$.cycleDays").value(3))
			.andExpect(jsonPath("$.days", hasSize(3)))
			.andExpect(jsonPath("$.days[0].notes").value("note0"))
			.andExpect(jsonPath("$.days[1].notes").value("note2"))
			.andExpect(jsonPath("$.days[2].notes").value("note3"))
			.andExpect(jsonPath("$.days[2].dayIndex").value(2))
			.andExpect(jsonPath("$.days[2].meals", hasSize(1)))
			.andExpect(jsonPath("$.days[2].meals[0].items", hasSize(2)));
		readPlan(coach, id, null).andExpect(jsonPath("$.days[1].notes").value("note2"))
			.andExpect(jsonPath("$.cycleDays").value(3))
			.andExpect(jsonPath("$.days[2].dayIndex").value(2))
			.andExpect(jsonPath("$.days[2].meals[0].mealType").value("DINNER"))
			.andExpect(jsonPath("$.days[2].meals[0].items[0].kind").value("FOOD"))
			.andExpect(jsonPath("$.days[2].meals[0].items[0].foodId").value(milk.getId().toString()))
			.andExpect(jsonPath("$.days[2].meals[0].items[0].quantityG").value(250.0))
			.andExpect(jsonPath("$.days[2].meals[0].items[1].kind").value("RECIPE"))
			.andExpect(jsonPath("$.days[2].meals[0].items[1].recipeId").value(recipeId))
			.andExpect(jsonPath("$.days[2].meals[0].items[1].ingredients", hasSize(2)));
		assertEquals(1, jdbc.queryForObject("SELECT count(*) FROM meal_item i JOIN meal m ON m.id = i.meal_id"
				+ " JOIN meal_plan_day d ON d.id = m.meal_plan_day_id WHERE d.day_index = 2 AND i.kind = 'RECIPE'",
				Integer.class));
		assertEquals(2, jdbc.queryForObject("SELECT count(*) FROM meal_item_ingredient", Integer.class));
	}

	// ---- day-count invariant under concurrent writes (I1)

	private static final String LOCK_PLAN = "SELECT 1 FROM meal_plan WHERE id = ? FOR UPDATE";

	/** What a concurrent DELETE of the last day commits: one day row fewer, cycle_days - 1. */
	private static final String DROP_LAST_DAY = "WITH d AS (DELETE FROM meal_plan_day WHERE meal_plan_id = ?"
			+ " AND day_index = 3 RETURNING meal_plan_id) UPDATE meal_plan SET cycle_days = cycle_days - 1"
			+ " WHERE id IN (SELECT meal_plan_id FROM d)";

	/** What a concurrent POST …/days commits: one day row more, cycle_days + 1. */
	private static final String APPEND_DAY = "WITH d AS (INSERT INTO meal_plan_day (meal_plan_id, day_index)"
			+ " VALUES (?, 4) RETURNING meal_plan_id) UPDATE meal_plan SET cycle_days = cycle_days + 1"
			+ " WHERE id IN (SELECT meal_plan_id FROM d)";

	private void assertDayCountConsistent(String id, int expected) {
		UUID planId = UUID.fromString(id);
		assertEquals(expected, jdbc.queryForObject("SELECT count(*) FROM meal_plan_day WHERE meal_plan_id = ?",
				Integer.class, planId));
		assertEquals(expected, jdbc.queryForObject("SELECT cycle_days FROM meal_plan WHERE id = ?", Integer.class,
				planId));
	}

	private Runnable expectOk(AtomicInteger status, ThrowingRequest request) {
		return () -> {
			try {
				status.set(request.perform().andReturn().getResponse().getStatus());
			}
			catch (Exception e) {
				throw new IllegalStateException(e);
			}
		};
	}

	@FunctionalInterface
	private interface ThrowingRequest {

		ResultActions perform() throws Exception;

	}

	@Test
	void saveDayKeepsCycleDaysWhenADayIsDeletedConcurrently() throws Exception {
		AppUser coach = coach("c@x.test");
		Food f = plain(coach, "Plain");
		String id = planId(coach, 4);
		AtomicInteger status = new AtomicInteger();

		Throwable outcome = RowLockRace.run(dataSource, LOCK_PLAN, DROP_LAST_DAY, UUID.fromString(id),
				expectOk(status, () -> saveDay(coach, id, 0, day(meal("LUNCH", grams(f.getId(), "100"))))));

		org.junit.jupiter.api.Assertions.assertNull(outcome);
		assertEquals(200, status.get());
		assertDayCountConsistent(id, 3);
		readPlan(coach, id, null).andExpect(jsonPath("$.cycleDays").value(3))
			.andExpect(jsonPath("$.days", hasSize(3)))
			.andExpect(jsonPath("$.days[0].meals[0].items", hasSize(1)));
	}

	@Test
	void updateDetailsKeepsCycleDaysWhenADayIsAddedConcurrently() throws Exception {
		AppUser coach = coach("c@x.test");
		String id = planId(coach, 4);
		AtomicInteger status = new AtomicInteger();

		Throwable outcome = RowLockRace.run(dataSource, LOCK_PLAN, APPEND_DAY, UUID.fromString(id),
				expectOk(status, () -> mockMvc.perform(auth(put("/api/v1/meal-plans/" + id), coach, null)
					.contentType(MediaType.APPLICATION_JSON)
					.content("{\"name\":\"Renamed\"}"))));

		org.junit.jupiter.api.Assertions.assertNull(outcome);
		assertEquals(200, status.get());
		assertDayCountConsistent(id, 5);
		readPlan(coach, id, null).andExpect(jsonPath("$.name").value("Renamed"))
			.andExpect(jsonPath("$.cycleDays").value(5));
		// The next appended day lands after the concurrent one, not on top of it.
		postPlan(coach, "/" + id + "/days").andExpect(status().isOk()).andExpect(jsonPath("$.cycleDays").value(6));
	}

	@Test
	void cannotDeleteLastDay() throws Exception {
		AppUser coach = coach("c@x.test");
		String id = planId(coach, 1);
		mockMvc.perform(auth(delete("/api/v1/meal-plans/" + id + "/days/0"), coach, null))
			.andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("MEAL_PLAN_LAST_DAY"));
	}

	@Test
	void dayIndexOutOfRangeIs404() throws Exception {
		AppUser coach = coach("c@x.test");
		String id = planId(coach, 2);
		postPlan(coach, "/" + id + "/days/5/duplicate").andExpect(status().isNotFound());
		mockMvc.perform(auth(delete("/api/v1/meal-plans/" + id + "/days/2"), coach, null))
			.andExpect(status().isNotFound());
	}

	// ---- totals skip removed rows

	@Test
	void totalsSkipRemovedItems() throws Exception {
		AppUser coach = coach("c@x.test");
		Food f = plain(coach, "Plain");
		String id = createNamed(coach, "P", 1);
		saveDay(coach, id, 0, day(meal("LUNCH", grams(f.getId(), "100"), grams(f.getId(), "200"))))
			.andExpect(status().isOk());
		jdbc.update("UPDATE meal_item SET is_removed = true WHERE quantity_g = 200");
		readPlan(coach, id, null).andExpect(jsonPath("$.days[0].meals[0].totals.kcal").value(100.0))
			.andExpect(jsonPath("$.days[0].totals.kcal").value(100.0));
	}

	// ---- access

	@Test
	void otherCoach404() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser other = coach("o@x.test");
		String id = planId(coach, 3);
		String url = "/api/v1/meal-plans/" + id;
		mockMvc.perform(auth(put(url), other, null).contentType(MediaType.APPLICATION_JSON).content("{\"name\":\"X\"}"))
			.andExpect(status().isNotFound());
		mockMvc.perform(auth(delete(url), other, null)).andExpect(status().isNotFound());
		postPlan(other, "/" + id + "/duplicate").andExpect(status().isNotFound());
		postPlan(other, "/" + id + "/days").andExpect(status().isNotFound());
		postPlan(other, "/" + id + "/days/0/duplicate").andExpect(status().isNotFound());
		mockMvc.perform(auth(delete(url + "/days/0"), other, null)).andExpect(status().isNotFound());
		list(other, "").andExpect(jsonPath("$.items", hasSize(0)));
		readPlan(coach, id, null).andExpect(status().isOk());
	}

	@Test
	void clientPlanIsNotATemplate() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "cl@x.test");
		String id = planId(coach, 3);
		jdbc.update("UPDATE meal_plan SET client_id = ?, start_date = DATE '2026-11-16', length_days = 7,"
				+ " status = 'ACTIVE' WHERE id = ?", client.getId(), UUID.fromString(id));
		String url = "/api/v1/meal-plans/" + id;
		readPlan(coach, id, null).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("MEAL_PLAN_NOT_FOUND"));
		mockMvc.perform(auth(put(url), coach, null).contentType(MediaType.APPLICATION_JSON).content("{\"name\":\"X\"}"))
			.andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("MEAL_PLAN_NOT_FOUND"));
		saveDay(coach, id, 0, day()).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("MEAL_PLAN_NOT_FOUND"));
		postPlan(coach, "/" + id + "/duplicate").andExpect(status().isNotFound());
		postPlan(coach, "/" + id + "/days").andExpect(status().isNotFound());
		postPlan(coach, "/" + id + "/days/0/duplicate").andExpect(status().isNotFound());
		mockMvc.perform(auth(delete(url + "/days/0"), coach, null)).andExpect(status().isNotFound());
		mockMvc.perform(auth(delete(url), coach, null)).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("MEAL_PLAN_NOT_FOUND"));
		list(coach, "").andExpect(jsonPath("$.items", hasSize(0)));
		assertEquals(3, jdbc.queryForObject("SELECT cycle_days FROM meal_plan WHERE id = ?", Integer.class,
				UUID.fromString(id)));
		assertEquals(3, jdbc.queryForObject("SELECT count(*) FROM meal_plan_day", Integer.class));
		assertEquals("Plan", jdbc.queryForObject("SELECT name FROM meal_plan WHERE id = ?", String.class,
				UUID.fromString(id)));
	}

}
