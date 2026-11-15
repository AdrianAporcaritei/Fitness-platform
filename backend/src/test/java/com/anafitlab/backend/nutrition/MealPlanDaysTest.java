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
import com.anafitlab.backend.support.TestFixtures;

import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;

class MealPlanDaysTest extends IntegrationTestBase {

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

	// ---- access

	@Test
	void requiresAuthentication() throws Exception {
		mockMvc.perform(get("/api/v1/meal-plans/" + UUID.randomUUID())).andExpect(status().isUnauthorized());
		mockMvc.perform(post("/api/v1/meal-plans").contentType(MediaType.APPLICATION_JSON).content("{}"))
			.andExpect(status().isUnauthorized());
	}

	@Test
	void clientAndAdminForbidden() throws Exception {
		AppUser client = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "k@x.test");
		AppUser admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "a@x.test");
		createPlan(client, "{\"name\":\"P\"}").andExpect(status().isForbidden());
		createPlan(admin, "{\"name\":\"P\"}").andExpect(status().isForbidden());
	}

	@Test
	void otherCoachGets404() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser other = coach("o@x.test");
		String id = planId(coach, 7);
		readPlan(other, id, null).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("MEAL_PLAN_NOT_FOUND"));
		saveDay(other, id, 0, day()).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("MEAL_PLAN_NOT_FOUND"));
		readPlan(coach, UUID.randomUUID(), null).andExpect(status().isNotFound());
	}

	@Test
	void dayIndexOutOfRange404() throws Exception {
		AppUser coach = coach("c@x.test");
		String id = planId(coach, 7);
		saveDay(coach, id, 7, day()).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("MEAL_PLAN_NOT_FOUND"));
		saveDay(coach, id, -1, day()).andExpect(status().isNotFound());
		saveDay(coach, id, 6, day()).andExpect(status().isOk());
	}

	// ---- create and save

	@Test
	void createMakesEmptyDays() throws Exception {
		AppUser coach = coach("c@x.test");
		createPlan(coach, "{\"name\":\"  Cut  \",\"description\":\"  \",\"cycleDays\":3}")
			.andExpect(status().isCreated())
			.andExpect(jsonPath("$.name").value("Cut"))
			.andExpect(jsonPath("$.description").doesNotExist())
			.andExpect(jsonPath("$.cycleDays").value(3))
			.andExpect(jsonPath("$.days", hasSize(3)))
			.andExpect(jsonPath("$.days[*].dayIndex", contains(0, 1, 2)))
			.andExpect(jsonPath("$.days[0].meals", hasSize(0)))
			.andExpect(jsonPath("$.days[0].notes").doesNotExist())
			.andExpect(jsonPath("$.days[0].totals.kcal").value(0.0))
			.andExpect(jsonPath("$.days[0].totals.fibreG").value(0.0))
			.andExpect(jsonPath("$.createdAt").exists())
			.andExpect(jsonPath("$.updatedAt").exists());
		createPlan(coach, "{\"name\":\"Default\"}").andExpect(status().isCreated())
			.andExpect(jsonPath("$.cycleDays").value(7))
			.andExpect(jsonPath("$.days", hasSize(7)));
		assertFieldCode(createPlan(coach, "{\"name\":\"X\",\"cycleDays\":15}"), "cycleDays", "OUT_OF_RANGE");
		assertFieldCode(createPlan(coach, "{\"name\":\"X\",\"cycleDays\":0}"), "cycleDays", "OUT_OF_RANGE");
		assertFieldCode(createPlan(coach, "{\"name\":\"  \"}"), "name", "REQUIRED");
		assertFieldCode(createPlan(coach, "{\"name\":\"" + "a".repeat(121) + "\"}"), "name", "TOO_LONG");
	}

	@Test
	void saveDayWithFoodItems() throws Exception {
		AppUser coach = coach("c@x.test");
		Food oats = oats(coach);
		String id = planId(coach, 7);
		String breakfast = "{\"mealType\":\"BREAKFAST\",\"name\":\" Early \",\"timeOfDay\":\"07:30\",\"items\":["
				+ grams(oats.getId(), "80") + "," + portions(libraryId("Whole egg"), "2") + "]}";
		String body = "{\"notes\":\"  Drink water  \",\"meals\":[" + breakfast + ","
				+ meal("LUNCH", grams(libraryId("Cottage cheese"), "150")) + "]}";
		saveDay(coach, id, 1, body, "ro").andExpect(status().isOk())
			.andExpect(jsonPath("$.days[1].dayIndex").value(1))
			.andExpect(jsonPath("$.days[1].notes").value("Drink water"))
			.andExpect(jsonPath("$.days[1].meals", hasSize(2)))
			.andExpect(jsonPath("$.days[1].meals[0].mealType").value("BREAKFAST"))
			.andExpect(jsonPath("$.days[1].meals[0].name").value("Early"))
			.andExpect(jsonPath("$.days[1].meals[0].timeOfDay").value("07:30"))
			.andExpect(jsonPath("$.days[1].meals[0].items[0].kind").value("FOOD"))
			.andExpect(jsonPath("$.days[1].meals[0].items[0].foodName").value("Oats"))
			.andExpect(jsonPath("$.days[1].meals[0].items[0].foodOwner").value("OWN"))
			.andExpect(jsonPath("$.days[1].meals[0].items[0].foodDeleted").value(false))
			.andExpect(jsonPath("$.days[1].meals[0].items[0].quantityG").value(80.0))
			.andExpect(jsonPath("$.days[1].meals[0].items[0].portionCount").doesNotExist())
			.andExpect(jsonPath("$.days[1].meals[0].items[0].recipeId").doesNotExist())
			.andExpect(jsonPath("$.days[1].meals[0].items[0].ingredients", hasSize(0)))
			.andExpect(jsonPath("$.days[1].meals[0].items[0].nutrients.kcal").value(311.2))
			.andExpect(jsonPath("$.days[1].meals[0].items[0].nutrients.proteinG").value(13.5))
			.andExpect(jsonPath("$.days[1].meals[0].items[0].nutrients.carbsG").value(53.0))
			.andExpect(jsonPath("$.days[1].meals[0].items[0].nutrients.fatG").value(5.5))
			.andExpect(jsonPath("$.days[1].meals[0].items[0].nutrients.fibreG").value(8.5))
			.andExpect(jsonPath("$.days[1].meals[0].items[1].foodName").value("Ou întreg"))
			.andExpect(jsonPath("$.days[1].meals[0].items[1].foodOwner").value("LIBRARY"))
			.andExpect(jsonPath("$.days[1].meals[0].items[1].portionName").value("ou"))
			.andExpect(jsonPath("$.days[1].meals[0].items[1].portionG").value(50.0))
			.andExpect(jsonPath("$.days[1].meals[0].items[1].portionCount").value(2.0))
			.andExpect(jsonPath("$.days[1].meals[0].items[1].quantityG").value(100.0))
			.andExpect(jsonPath("$.days[1].meals[0].items[1].nutrients.kcal").value(143.0))
			.andExpect(jsonPath("$.days[1].meals[0].totals.kcal").value(454.2))
			.andExpect(jsonPath("$.days[1].meals[0].totals.proteinG").value(26.1))
			.andExpect(jsonPath("$.days[1].meals[0].totals.carbsG").value(53.7))
			.andExpect(jsonPath("$.days[1].meals[0].totals.fatG").value(15.0))
			.andExpect(jsonPath("$.days[1].meals[0].totals.fibreG").value(8.5))
			.andExpect(jsonPath("$.days[1].meals[1].mealType").value("LUNCH"))
			.andExpect(jsonPath("$.days[1].meals[1].name").doesNotExist())
			.andExpect(jsonPath("$.days[1].meals[1].timeOfDay").doesNotExist())
			.andExpect(jsonPath("$.days[1].meals[1].items[0].foodName").value("Brânză cottage"))
			.andExpect(jsonPath("$.days[1].meals[1].items[0].nutrients.proteinG").value(16.7))
			.andExpect(jsonPath("$.days[1].meals[1].totals.kcal").value(147.0))
			.andExpect(jsonPath("$.days[1].totals.kcal").value(601.2))
			.andExpect(jsonPath("$.days[1].totals.proteinG").value(42.8))
			.andExpect(jsonPath("$.days[1].totals.carbsG").value(58.8))
			.andExpect(jsonPath("$.days[1].totals.fatG").value(21.5))
			.andExpect(jsonPath("$.days[1].totals.fibreG").value(8.5))
			.andExpect(jsonPath("$.days[0].meals", hasSize(0)));
		assertEquals(new BigDecimal("2.00"),
				jdbc.queryForObject("SELECT portion_count FROM meal_item WHERE position = 2", BigDecimal.class));
		readPlan(coach, id, "en").andExpect(status().isOk())
			.andExpect(jsonPath("$.days[1].meals[0].items[1].foodName").value("Whole egg"))
			.andExpect(jsonPath("$.days[1].totals.kcal").value(601.2));
	}

	// ---- recipes

	@Test
	void recipeItemCopiesScaledIngredients() throws Exception {
		AppUser coach = coach("c@x.test");
		Food oats = oats(coach);
		UUID milk = libraryId("Milk 1.5% fat");
		String recipeId = createRecipe(coach, 2, ingredient(oats.getId(), "80"), ingredient(milk, "200"));
		String id = planId(coach, 7);
		saveDay(coach, id, 0, day(meal("BREAKFAST", recipe(recipeId, "1.5")))).andExpect(status().isOk())
			.andExpect(jsonPath("$.days[0].meals[0].items[0].kind").value("RECIPE"))
			.andExpect(jsonPath("$.days[0].meals[0].items[0].recipeId").value(recipeId))
			.andExpect(jsonPath("$.days[0].meals[0].items[0].recipeTitle").value("Porridge"))
			.andExpect(jsonPath("$.days[0].meals[0].items[0].recipeDeleted").value(false))
			.andExpect(jsonPath("$.days[0].meals[0].items[0].servings").value(1.5))
			.andExpect(jsonPath("$.days[0].meals[0].items[0].foodId").doesNotExist())
			.andExpect(jsonPath("$.days[0].meals[0].items[0].quantityG").doesNotExist())
			.andExpect(jsonPath("$.days[0].meals[0].items[0].ingredients", hasSize(2)))
			.andExpect(jsonPath("$.days[0].meals[0].items[0].ingredients[0].foodId").value(oats.getId().toString()))
			.andExpect(jsonPath("$.days[0].meals[0].items[0].ingredients[0].foodName").value("Oats"))
			.andExpect(jsonPath("$.days[0].meals[0].items[0].ingredients[0].foodOwner").value("OWN"))
			.andExpect(jsonPath("$.days[0].meals[0].items[0].ingredients[0].quantityG").value(60.0))
			.andExpect(jsonPath("$.days[0].meals[0].items[0].ingredients[0].nutrients.kcal").value(233.4))
			.andExpect(jsonPath("$.days[0].meals[0].items[0].ingredients[0].nutrients.proteinG").value(10.1))
			.andExpect(jsonPath("$.days[0].meals[0].items[0].ingredients[1].foodOwner").value("LIBRARY"))
			.andExpect(jsonPath("$.days[0].meals[0].items[0].ingredients[1].quantityG").value(150.0))
			.andExpect(jsonPath("$.days[0].meals[0].items[0].ingredients[1].nutrients.kcal").value(69.0))
			.andExpect(jsonPath("$.days[0].meals[0].items[0].ingredients[1].nutrients.proteinG").value(5.0))
			.andExpect(jsonPath("$.days[0].meals[0].items[0].nutrients.kcal").value(302.4))
			.andExpect(jsonPath("$.days[0].meals[0].items[0].nutrients.proteinG").value(15.1))
			.andExpect(jsonPath("$.days[0].meals[0].items[0].nutrients.carbsG").value(47.2))
			.andExpect(jsonPath("$.days[0].meals[0].items[0].nutrients.fatG").value(6.4))
			.andExpect(jsonPath("$.days[0].meals[0].items[0].nutrients.fibreG").value(6.4))
			.andExpect(jsonPath("$.days[0].totals.kcal").value(302.4));
		assertEquals(2, jdbc.queryForObject("SELECT count(*) FROM meal_item_ingredient WHERE source_recipe_ingredient_id IS NOT NULL"
				+ " AND portion_count IS NULL", Integer.class));
	}

	@Test
	void recipeEditDoesNotReachSavedDay() throws Exception {
		AppUser coach = coach("c@x.test");
		Food oats = oats(coach);
		UUID milk = libraryId("Milk 1.5% fat");
		String recipeId = createRecipe(coach, 2, ingredient(oats.getId(), "80"), ingredient(milk, "200"));
		String id = planId(coach, 7);
		String body = day(meal("BREAKFAST", recipe(recipeId, "1.5")));
		saveDay(coach, id, 0, body).andExpect(status().isOk());
		mockMvc.perform(auth(put("/api/v1/recipes/" + recipeId), coach, null).contentType(MediaType.APPLICATION_JSON)
			.content(recipeBody(2, ingredient(oats.getId(), "100"), ingredient(milk, "200"))))
			.andExpect(status().isOk());
		readPlan(coach, id, null).andExpect(status().isOk())
			.andExpect(jsonPath("$.days[0].meals[0].items[0].ingredients[0].quantityG").value(60.0));
		saveDay(coach, id, 0, body).andExpect(status().isOk())
			.andExpect(jsonPath("$.days[0].meals[0].items[0].ingredients[0].quantityG").value(75.0))
			.andExpect(jsonPath("$.days[0].meals[0].items[0].ingredients[0].nutrients.kcal").value(291.8));
	}

	// ---- replacement

	@Test
	void saveReplacesDay() throws Exception {
		AppUser coach = coach("c@x.test");
		Food a = plain(coach, "A");
		String id = planId(coach, 7);
		String first = saveDay(coach, id, 0, day(meal("BREAKFAST", grams(a.getId(), "10")), meal("DINNER")))
			.andExpect(status().isOk())
			.andReturn()
			.getResponse()
			.getContentAsString();
		String oldItemId = json.readTree(first).at("/days/0/meals/0/items/0/id").asString();
		saveDay(coach, id, 0, day(meal("SNACK", grams(a.getId(), "20")))).andExpect(status().isOk())
			.andExpect(jsonPath("$.days[0].meals", hasSize(1)))
			.andExpect(jsonPath("$.days[0].meals[0].mealType").value("SNACK"))
			.andExpect(jsonPath("$.days[0].meals[0].items[0].quantityG").value(20.0))
			.andExpect(jsonPath("$.days[0].meals[0].items[0].id").value(not(oldItemId)));
		assertEquals(1, jdbc.queryForObject("SELECT count(*) FROM meal", Integer.class));
		assertEquals(1, jdbc.queryForObject("SELECT count(*) FROM meal_item", Integer.class));
	}

	// ---- validation

	@Test
	void validationCodes() throws Exception {
		AppUser coach = coach("c@x.test");
		Food a = plain(coach, "A");
		String id = planId(coach, 7);
		String recipeId = createRecipe(coach, 1, ingredient(a.getId(), "100"));
		String ok = grams(a.getId(), "10");

		assertFieldCode(saveDay(coach, id, 0, day(Collections.nCopies(9, meal("SNACK")).toArray(String[]::new))),
				"meals", "TOO_MANY");
		assertFieldCode(saveDay(coach, id, 0, day(meal("SNACK", Collections.nCopies(31, ok).toArray(String[]::new)))),
				"meals[0].items", "TOO_MANY");
		assertFieldCode(saveDay(coach, id, 0, day(meal("SNACK", "{\"kind\":\"FOOD\",\"foodId\":\"" + a.getId() + "\"}"))),
				"meals[0].items[0].quantityG", "REQUIRED");
		assertFieldCode(saveDay(coach, id, 0, day(meal("SNACK", "{\"kind\":\"FOOD\",\"foodId\":\"" + a.getId()
				+ "\",\"quantityG\":10,\"servings\":1}"))), "meals[0].items[0].servings", "NOT_ALLOWED");
		assertFieldCode(saveDay(coach, id, 0, day(meal("SNACK", "{\"kind\":\"RECIPE\",\"recipeId\":\"" + recipeId + "\"}"))),
				"meals[0].items[0].servings", "REQUIRED");
		assertFieldCode(saveDay(coach, id, 0, day(meal("SNACK", recipe(recipeId, "20.01")))),
				"meals[0].items[0].servings", "OUT_OF_RANGE");
		saveDay(coach, id, 0, day("{\"mealType\":\"SNACK\",\"timeOfDay\":\"25:00\",\"items\":[]}"))
			.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("VALIDATION_FAILED"))
			.andExpect(jsonPath("$.errors[0].field").value("meals[0].timeOfDay"));
		assertFieldCode(saveDay(coach, id, 0, day("{\"mealType\":\"SNACK\",\"name\":\"" + "n".repeat(61) + "\",\"items\":[]}")),
				"meals[0].name", "TOO_LONG");
		assertEquals(0, jdbc.queryForObject("SELECT count(*) FROM meal", Integer.class));
	}

	@Test
	void foodAndRecipeNotAllowed() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser other = coach("o@x.test");
		AppUser client = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "k@x.test");
		Food clientFood = plain(client, "Client food");
		Food otherFood = plain(other, "Other food");
		String otherRecipe = createRecipe(other, 1, ingredient(otherFood.getId(), "100"));
		String id = planId(coach, 7);
		ResultActions result = saveDay(coach, id, 0, day(meal("SNACK", grams(clientFood.getId(), "10"),
				grams(otherFood.getId(), "10"), recipe(otherRecipe, "1"), recipe(UUID.randomUUID(), "1"))));
		assertFieldCode(result, "meals[0].items[0].foodId", "FOOD_NOT_ALLOWED");
		assertFieldCode(result, "meals[0].items[1].foodId", "FOOD_NOT_ALLOWED");
		assertFieldCode(result, "meals[0].items[2].recipeId", "RECIPE_NOT_ALLOWED");
		assertFieldCode(result, "meals[0].items[3].recipeId", "RECIPE_NOT_ALLOWED");
		result.andExpect(jsonPath("$.errors", hasSize(4)));
	}

	// ---- deleted content

	@Test
	void deletedFoodAndRecipeStayInDay() throws Exception {
		AppUser coach = coach("c@x.test");
		Food f = plain(coach, "F");
		String recipeId = createRecipe(coach, 1, ingredient(f.getId(), "100"));
		String id = planId(coach, 7);
		String body = day(meal("LUNCH", grams(f.getId(), "50"), recipe(recipeId, "1")));
		saveDay(coach, id, 0, body).andExpect(status().isOk());
		mockMvc.perform(auth(delete("/api/v1/foods/" + f.getId()), coach, null)).andExpect(status().isNoContent());
		mockMvc.perform(auth(delete("/api/v1/recipes/" + recipeId), coach, null)).andExpect(status().isNoContent());

		readPlan(coach, id, null).andExpect(status().isOk())
			.andExpect(jsonPath("$.days[0].meals[0].items[0].foodDeleted").value(true))
			.andExpect(jsonPath("$.days[0].meals[0].items[1].recipeDeleted").value(true))
			.andExpect(jsonPath("$.days[0].meals[0].items[1].ingredients[0].foodDeleted").value(true));
		saveDay(coach, id, 0, body).andExpect(status().isOk())
			.andExpect(jsonPath("$.days[0].meals[0].items", hasSize(2)));
		assertFieldCode(saveDay(coach, id, 1, day(meal("LUNCH", grams(f.getId(), "50")))), "meals[0].items[0].foodId",
				"FOOD_NOT_ALLOWED");
		assertFieldCode(saveDay(coach, id, 1, day(meal("LUNCH", recipe(recipeId, "1")))), "meals[0].items[0].recipeId",
				"RECIPE_NOT_ALLOWED");
	}

	// ---- limits

	@Test
	void largestDayFits() throws Exception {
		AppUser coach = coach("c@x.test");
		Food fat = food(coach, "Oil", "900.0", "0.0", "0.0", "100.0", null);
		String id = planId(coach, 7);
		List<String> meals = new ArrayList<>();
		for (int m = 0; m < 8; m++) {
			meals.add(meal("SNACK", Collections.nCopies(30, grams(fat.getId(), "5000")).toArray(String[]::new)));
		}
		saveDay(coach, id, 0, day(meals.toArray(String[]::new))).andExpect(status().isOk())
			.andExpect(jsonPath("$.days[0].meals", hasSize(8)))
			.andExpect(jsonPath("$.days[0].meals[7].items", hasSize(30)))
			.andExpect(jsonPath("$.days[0].totals.kcal").value(10800000.0));
	}

}
