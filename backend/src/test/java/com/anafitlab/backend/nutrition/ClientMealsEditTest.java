package com.anafitlab.backend.nutrition;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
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
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.nutrition.entity.Food;
import com.anafitlab.backend.nutrition.entity.FoodSource;
import com.anafitlab.backend.nutrition.repository.FoodRepository;
import com.anafitlab.backend.nutrition.repository.MealPlanDayRepository;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.MutableClock;
import com.anafitlab.backend.support.TestFixtures;

import tools.jackson.databind.ObjectMapper;

class ClientMealsEditTest extends IntegrationTestBase {

	/** The client (Europe/Bucharest) is on Wednesday 2026-11-18 at this instant. */
	private static final Instant NOW = Instant.parse("2026-11-18T09:00:00Z");

	private static final String TODAY = "2026-11-18";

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
	MealPlanDayRepository dayRepository;

	@Autowired
	MutableClock clock;

	private AppUser coach;

	private AppUser client;

	@BeforeEach
	void setUp() {
		clock.set(NOW);
		coach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach@x.test");
		client = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "client@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
	}

	// ---- helpers

	private MockHttpServletRequestBuilder auth(MockHttpServletRequestBuilder b, AppUser actor) {
		return b.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor));
	}

	private Food food(AppUser owner, String name, String kcal) {
		return food(owner, name, kcal, null);
	}

	private Food food(AppUser owner, String name, String kcal, String portionG) {
		Food f = new Food();
		f.setOwnerId(owner.getId());
		f.setSource(owner.getRole() == Role.CLIENT ? FoodSource.CLIENT : FoodSource.COACH);
		f.setName(name);
		f.setKcal100g(new BigDecimal(kcal));
		f.setProtein100g(new BigDecimal("10.0"));
		f.setCarbs100g(new BigDecimal("20.0"));
		f.setFat100g(new BigDecimal("5.0"));
		if (portionG != null) {
			f.setPortionName("piece");
			f.setPortionG(new BigDecimal(portionG));
		}
		return foods.saveAndFlush(f);
	}

	private String recipe(AppUser owner, String visibility, Food a, String gramsA, Food b, String gramsB)
			throws Exception {
		String response = mockMvc
			.perform(auth(post("/api/v1/recipes"), owner).contentType(MediaType.APPLICATION_JSON)
				.content("{\"title\":\"Porridge\",\"servings\":2,\"visibility\":\"" + visibility
						+ "\",\"ingredients\":[{\"foodId\":\"" + a.getId() + "\",\"quantityG\":" + gramsA
						+ "},{\"foodId\":\"" + b.getId() + "\",\"quantityG\":" + gramsB + "}]}"))
			.andExpect(status().isCreated())
			.andReturn()
			.getResponse()
			.getContentAsString();
		return json.readTree(response).get("id").asString();
	}

	private String template(AppUser owner, int cycleDays) throws Exception {
		String response = mockMvc
			.perform(auth(post("/api/v1/meal-plans"), owner).contentType(MediaType.APPLICATION_JSON)
				.content("{\"name\":\"Cut\",\"description\":null,\"cycleDays\":" + cycleDays + "}"))
			.andExpect(status().isCreated())
			.andReturn()
			.getResponse()
			.getContentAsString();
		return json.readTree(response).get("id").asString();
	}

	private void saveDay(AppUser owner, String templateId, int dayIndex, String... items) throws Exception {
		String body = "{\"notes\":null,\"meals\":[{\"mealType\":\"LUNCH\",\"items\":[" + String.join(",", items)
				+ "]}]}";
		mockMvc
			.perform(auth(put("/api/v1/meal-plans/" + templateId + "/days/" + dayIndex), owner)
				.contentType(MediaType.APPLICATION_JSON)
				.content(body))
			.andExpect(status().isOk());
	}

	private static String grams(Object foodId, String g) {
		return "{\"kind\":\"FOOD\",\"foodId\":\"" + foodId + "\",\"quantityG\":" + g + "}";
	}

	private static String servings(Object recipeId, String s) {
		return "{\"kind\":\"RECIPE\",\"recipeId\":\"" + recipeId + "\",\"servings\":" + s + "}";
	}

	private String assigned(AppUser actor, String templateId, AppUser forClient, String start, int length)
			throws Exception {
		String response = mockMvc
			.perform(auth(post("/api/v1/meal-plans/" + templateId + "/assign"), actor)
				.contentType(MediaType.APPLICATION_JSON)
				.content("{\"clientId\":\"" + forClient.getId() + "\",\"startDate\":\"" + start + "\",\"lengthDays\":"
						+ length + "}"))
			.andExpect(status().isCreated())
			.andReturn()
			.getResponse()
			.getContentAsString();
		return json.readTree(response).get("id").asString();
	}

	/** A one-day template holding the items, assigned to the client for today. */
	private String planToday(AppUser forClient, String... items) throws Exception {
		String t = template(coach, 1);
		saveDay(coach, t, 0, items);
		return assigned(coach, t, forClient, TODAY, 1);
	}

	private UUID mealId(String plan, int dayIndex) {
		return jdbc.queryForObject("""
				SELECT m.id FROM meal m JOIN meal_plan_day d ON d.id = m.meal_plan_day_id
				WHERE d.meal_plan_id = ?::uuid AND d.day_index = ?""", UUID.class, plan, dayIndex);
	}

	private UUID itemId(String plan, int dayIndex, int position) {
		return jdbc.queryForObject("SELECT id FROM meal_item WHERE meal_id = ? AND position = ?", UUID.class,
				mealId(plan, dayIndex), position);
	}

	private ResultActions patchItem(AppUser actor, AppUser forClient, Object itemId, String body) throws Exception {
		return mockMvc.perform(auth(patch("/api/v1/clients/" + forClient.getId() + "/meal-items/" + itemId), actor)
			.contentType(MediaType.APPLICATION_JSON)
			.content(body));
	}

	private ResultActions addItem(AppUser actor, AppUser forClient, Object mealId, String body) throws Exception {
		return mockMvc.perform(auth(post("/api/v1/clients/" + forClient.getId() + "/meals/" + mealId + "/items"), actor)
			.contentType(MediaType.APPLICATION_JSON)
			.content(body));
	}

	private ResultActions deleteItem(AppUser actor, AppUser forClient, Object itemId) throws Exception {
		return mockMvc
			.perform(auth(delete("/api/v1/clients/" + forClient.getId() + "/meal-items/" + itemId), actor));
	}

	private ResultActions day(AppUser actor, String date) throws Exception {
		return mockMvc.perform(auth(get("/api/v1/clients/" + client.getId() + "/meal-days/" + date), actor));
	}

	private static void assertCode(ResultActions result, int status, String code) throws Exception {
		result.andExpect(status().is(status)).andExpect(jsonPath("$.code").value(code));
	}

	private static void assertFieldCode(ResultActions result, String field, String code) throws Exception {
		result.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("VALIDATION_FAILED"))
			.andExpect(jsonPath("$.errors[?(@.field=='" + field + "')].code").value(hasItem(code)));
	}

	/** The id of the item at this index of the first meal in a returned day. */
	private UUID itemAt(ResultActions result, int index) throws Exception {
		return UUID.fromString(json.readTree(result.andReturn().getResponse().getContentAsString())
			.get("meals")
			.get(0)
			.get("items")
			.get(index)
			.get("id")
			.asString());
	}

	private UUID ingredientId(UUID item, int position) {
		return jdbc.queryForObject("SELECT id FROM meal_item_ingredient WHERE meal_item_id = ? AND position = ?",
				UUID.class, item, position);
	}

	private ResultActions patchIngredient(AppUser actor, Object id, String body) throws Exception {
		return mockMvc
			.perform(auth(patch("/api/v1/clients/" + client.getId() + "/meal-item-ingredients/" + id), actor)
				.contentType(MediaType.APPLICATION_JSON)
				.content(body));
	}

	private ResultActions deleteIngredient(AppUser actor, Object id) throws Exception {
		return mockMvc
			.perform(auth(delete("/api/v1/clients/" + client.getId() + "/meal-item-ingredients/" + id), actor));
	}

	private ResultActions addIngredient(AppUser actor, Object itemId, String body) throws Exception {
		return mockMvc
			.perform(auth(post("/api/v1/clients/" + client.getId() + "/meal-items/" + itemId + "/ingredients"), actor)
				.contentType(MediaType.APPLICATION_JSON)
				.content(body));
	}

	/** A plan today with one recipe item (2 servings of: A 80 g at 100 kcal/100 g, B 200 g at 250 kcal/100 g). */
	private String recipePlan(Food a, Food b) throws Exception {
		return planToday(client, servings(recipe(coach, "PRIVATE", a, "80", b, "200"), "2"));
	}

	// ---- tests

	private static final String MEAL = "{\"mealType\":\"SNACK\",\"name\":\"  Pre-workout \",\"timeOfDay\":\"16:30\"}";

	private ResultActions addMeal(AppUser actor, String date, String body) throws Exception {
		return mockMvc.perform(auth(post("/api/v1/clients/" + client.getId() + "/meal-days/" + date + "/meals"), actor)
			.contentType(MediaType.APPLICATION_JSON)
			.content(body));
	}

	private ResultActions updateMeal(AppUser actor, Object mealId, String body) throws Exception {
		return mockMvc.perform(auth(patch("/api/v1/clients/" + client.getId() + "/meals/" + mealId), actor)
			.contentType(MediaType.APPLICATION_JSON)
			.content(body));
	}

	private ResultActions deleteMeal(AppUser actor, Object mealId) throws Exception {
		return mockMvc.perform(auth(delete("/api/v1/clients/" + client.getId() + "/meals/" + mealId), actor));
	}

	@Test
	void addUpdateDeleteMeal() throws Exception {
		Food a = food(coach, "Oats", "100.0");
		String plan = planToday(client, grams(a.getId(), "100"));

		addMeal(coach, TODAY, MEAL).andExpect(status().isCreated())
			.andExpect(jsonPath("$.meals", hasSize(2)))
			.andExpect(jsonPath("$.meals[1].mealType").value("SNACK"))
			.andExpect(jsonPath("$.meals[1].name").value("Pre-workout"))
			.andExpect(jsonPath("$.meals[1].timeOfDay").value("16:30"))
			.andExpect(jsonPath("$.meals[1].items", hasSize(0)));

		UUID added = jdbc.queryForObject("SELECT id FROM meal WHERE name = 'Pre-workout'", UUID.class);
		updateMeal(coach, added, "{\"mealType\":\"DINNER\",\"name\":\" \",\"timeOfDay\":null}")
			.andExpect(status().isOk())
			.andExpect(jsonPath("$.meals[1].mealType").value("DINNER"))
			.andExpect(jsonPath("$.meals[1].name").value(nullValue()))
			.andExpect(jsonPath("$.meals[1].timeOfDay").value(nullValue()));

		// The client adds an item to the new meal; deleting the meal drops it from the totals.
		addItem(client, client, added, grams(a.getId(), "50")).andExpect(status().isCreated())
			.andExpect(jsonPath("$.totals.kcal").value(150.0));
		deleteMeal(coach, added).andExpect(status().isOk())
			.andExpect(jsonPath("$.meals", hasSize(1)))
			.andExpect(jsonPath("$.totals.kcal").value(100.0));
		assertThat(jdbc.queryForObject("SELECT count(*) FROM meal_item WHERE meal_id = ?", Integer.class, added))
			.isZero();

		deleteMeal(coach, mealId(plan, 0)).andExpect(status().isOk())
			.andExpect(jsonPath("$.meals", hasSize(0)))
			.andExpect(jsonPath("$.totals.kcal").value(0.0));
		assertCode(deleteMeal(coach, added), 404, "MEAL_NOT_FOUND");
		assertCode(updateMeal(coach, UUID.randomUUID(), MEAL), 404, "MEAL_NOT_FOUND");
		updateMeal(coach, UUID.randomUUID(), "{\"name\":\"x\"}").andExpect(status().isBadRequest());
	}

	@Test
	void mealLimitsAndLocks() throws Exception {
		Food a = food(coach, "Oats", "100.0");
		String t = template(coach, 2);
		saveDay(coach, t, 0, grams(a.getId(), "100"));
		saveDay(coach, t, 1, grams(a.getId(), "100"));
		String plan = assigned(coach, t, client, TODAY, 2);
		// Shift the plan so that its first day is yesterday (assigning in the past is not allowed).
		jdbc.update("UPDATE meal_plan SET start_date = '2026-11-17' WHERE id = ?::uuid", plan);

		for (int i = 1; i < 8; i++) {
			addMeal(coach, TODAY, MEAL).andExpect(status().isCreated());
		}
		addMeal(coach, TODAY, MEAL).andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[?(@.field=='meals')].code").value(hasItem("TOO_MANY")));

		assertCode(addMeal(coach, "2026-11-17", MEAL), 409, "DAY_LOCKED");
		assertCode(updateMeal(coach, mealId(plan, 0), MEAL), 409, "DAY_LOCKED");
		assertCode(deleteMeal(coach, mealId(plan, 0)), 409, "DAY_LOCKED");
		assertCode(addMeal(coach, "2026-11-25", MEAL), 404, "MEAL_DAY_NOT_FOUND");
		assertCode(addMeal(coach, "2026-11-16", MEAL), 404, "MEAL_DAY_NOT_FOUND");

		// Another coach's plan is not this coach's day.
		AppUser other = fixtures.user(Role.COACH, UserStatus.ACTIVE, "other@x.test");
		assertCode(addMeal(other, TODAY, MEAL), 404, "CLIENT_NOT_FOUND");

		addMeal(coach, TODAY, "{\"name\":\"x\"}").andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[?(@.field=='mealType')].code").value(hasItem("REQUIRED")));
		addMeal(coach, TODAY, "{\"mealType\":\"LUNCH\",\"timeOfDay\":\"25:00\"}")
			.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[?(@.field=='timeOfDay')].code").value(hasItem("INVALID")));
	}

	@Test
	void clientCannotManageMeals() throws Exception {
		Food a = food(coach, "Oats", "100.0");
		String plan = planToday(client, grams(a.getId(), "100"));
		addMeal(client, TODAY, MEAL).andExpect(status().isForbidden());
		updateMeal(client, mealId(plan, 0), MEAL).andExpect(status().isForbidden());
		deleteMeal(client, mealId(plan, 0)).andExpect(status().isForbidden());
	}

	@Test
	void pausedCoachCannot() throws Exception {
		Food a = food(coach, "Oats", "100.0");
		String plan = planToday(client, grams(a.getId(), "100"));
		jdbc.update("UPDATE coach_client SET status = 'PAUSED' WHERE client_id = ?", client.getId());
		assertCode(addMeal(coach, TODAY, MEAL), 404, "CLIENT_NOT_FOUND");
		assertCode(updateMeal(coach, mealId(plan, 0), MEAL), 404, "CLIENT_NOT_FOUND");
		assertCode(deleteMeal(coach, mealId(plan, 0)), 404, "CLIENT_NOT_FOUND");
	}

}
