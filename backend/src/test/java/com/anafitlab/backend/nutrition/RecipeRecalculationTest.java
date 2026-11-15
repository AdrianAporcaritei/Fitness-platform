package com.anafitlab.backend.nutrition;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.math.BigDecimal;
import java.sql.Timestamp;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.nutrition.entity.Food;
import com.anafitlab.backend.nutrition.entity.FoodSource;
import com.anafitlab.backend.nutrition.repository.FoodRepository;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.TestFixtures;

import tools.jackson.databind.ObjectMapper;

class RecipeRecalculationTest extends IntegrationTestBase {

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

	private AppUser coach() {
		return fixtures.user(Role.COACH, UserStatus.ACTIVE, "c@x.test");
	}

	private Food food(AppUser owner, String name, String kcal, String portionName, String portionG) {
		Food f = new Food();
		f.setOwnerId(owner.getId());
		f.setSource(FoodSource.COACH);
		f.setName(name);
		f.setKcal100g(new BigDecimal(kcal));
		f.setProtein100g(new BigDecimal("10.0"));
		f.setCarbs100g(new BigDecimal("10.0"));
		f.setFat100g(new BigDecimal("1.0"));
		f.setPortionName(portionName);
		f.setPortionG(portionG == null ? null : new BigDecimal(portionG));
		return foods.saveAndFlush(f);
	}

	private static String foodBody(String name, String kcal, String portionName, String portionG) {
		return "{\"name\":\"" + name + "\",\"kcal100g\":" + kcal
				+ ",\"protein100g\":10.0,\"carbs100g\":10.0,\"fat100g\":1.0,\"portionName\":"
				+ (portionName == null ? "null" : "\"" + portionName + "\"") + ",\"portionG\":" + portionG + "}";
	}

	private static String recipeBody(String title, String... ingredients) {
		return "{\"title\":\"" + title + "\",\"servings\":1,\"visibility\":\"PRIVATE\",\"ingredients\":["
				+ String.join(",", ingredients) + "]}";
	}

	private static String grams(Object foodId, String g) {
		return "{\"foodId\":\"" + foodId + "\",\"quantityG\":" + g + "}";
	}

	private static String portions(Object foodId, String n) {
		return "{\"foodId\":\"" + foodId + "\",\"portionCount\":" + n + "}";
	}

	private ResultActions createRecipe(AppUser a, String body) throws Exception {
		return mockMvc.perform(post("/api/v1/recipes").header(HttpHeaders.AUTHORIZATION, fixtures.bearer(a))
			.contentType(MediaType.APPLICATION_JSON).content(body));
	}

	private String createdRecipe(AppUser a, String body) throws Exception {
		String r = createRecipe(a, body).andExpect(status().isCreated()).andReturn().getResponse().getContentAsString();
		return json.readTree(r).get("id").asString();
	}

	private ResultActions putRecipe(AppUser a, String id, String body) throws Exception {
		return mockMvc.perform(put("/api/v1/recipes/" + id).header(HttpHeaders.AUTHORIZATION, fixtures.bearer(a))
			.contentType(MediaType.APPLICATION_JSON).content(body));
	}

	private ResultActions getRecipe(AppUser a, String id) throws Exception {
		return mockMvc.perform(get("/api/v1/recipes/" + id).header(HttpHeaders.AUTHORIZATION, fixtures.bearer(a)));
	}

	private ResultActions putFood(AppUser a, Object id, String body) throws Exception {
		return mockMvc.perform(put("/api/v1/foods/" + id).header(HttpHeaders.AUTHORIZATION, fixtures.bearer(a))
			.contentType(MediaType.APPLICATION_JSON).content(body));
	}

	private Timestamp updatedAt(String id) {
		return jdbc.queryForObject("SELECT updated_at FROM recipe WHERE id = ?::uuid", Timestamp.class, id);
	}

	@Test
	void foodUpdateRecalculatesRecipes() throws Exception {
		AppUser coach = coach();
		Food oats = food(coach, "Oats", "389.0", null, null);
		Food other = food(coach, "Rice", "130.0", null, null);
		String used = createdRecipe(coach, recipeBody("Porridge", grams(oats.getId(), "80")));
		String unrelated = createdRecipe(coach, recipeBody("Rice", grams(other.getId(), "100")));
		Timestamp before = updatedAt(unrelated);

		putFood(coach, oats.getId(), foodBody("Oats", "400.0", null, "null")).andExpect(status().isOk());

		getRecipe(coach, used).andExpect(status().isOk())
			.andExpect(jsonPath("$.ingredients[0].kcal").value(320.0))
			.andExpect(jsonPath("$.kcal").value(320.0));
		assertEquals(new BigDecimal("320.0"), jdbc.queryForObject("SELECT kcal FROM recipe WHERE id = ?::uuid", BigDecimal.class, used));
		assertEquals(before, updatedAt(unrelated));
	}

	@Test
	void foodPortionChangeKeepsGrams() throws Exception {
		AppUser coach = coach();
		Food egg = food(coach, "Egg", "140.0", "egg", "50.0");
		String id = createdRecipe(coach, recipeBody("Eggs", portions(egg.getId(), "2")));

		putFood(coach, egg.getId(), foodBody("Egg", "150.0", "egg", "50.0")).andExpect(status().isOk());
		getRecipe(coach, id).andExpect(jsonPath("$.ingredients[0].quantityG").value(100.0))
			.andExpect(jsonPath("$.ingredients[0].portionCount").value(2.0))
			.andExpect(jsonPath("$.ingredients[0].kcal").value(150.0));

		putFood(coach, egg.getId(), foodBody("Egg", "150.0", "egg", "60.0")).andExpect(status().isOk());
		getRecipe(coach, id).andExpect(jsonPath("$.ingredients[0].quantityG").value(100.0))
			.andExpect(jsonPath("$.ingredients[0].portionCount").doesNotExist());
		assertNull(jdbc.queryForObject("SELECT portion_count FROM recipe_ingredient", BigDecimal.class));
	}

	@Test
	void foodPortionRemovedKeepsGrams() throws Exception {
		AppUser coach = coach();
		Food egg = food(coach, "Egg", "140.0", "egg", "50.0");
		String id = createdRecipe(coach, recipeBody("Eggs", portions(egg.getId(), "2")));

		putFood(coach, egg.getId(), foodBody("Egg", "140.0", null, "null")).andExpect(status().isOk());

		getRecipe(coach, id).andExpect(jsonPath("$.ingredients[0].quantityG").value(100.0))
			.andExpect(jsonPath("$.ingredients[0].portionCount").doesNotExist());
		assertNull(jdbc.queryForObject("SELECT portion_count FROM recipe_ingredient", BigDecimal.class));
	}

	@Test
	void deletedFoodStaysInRecipe() throws Exception {
		AppUser coach = coach();
		Food gone = food(coach, "Gone", "200.0", null, null);
		Food keep = food(coach, "Keep", "100.0", null, null);
		String a = createdRecipe(coach, recipeBody("A", grams(gone.getId(), "100"), grams(keep.getId(), "100")));

		mockMvc.perform(delete("/api/v1/foods/" + gone.getId()).header(HttpHeaders.AUTHORIZATION, fixtures.bearer(coach)))
			.andExpect(status().isNoContent());

		getRecipe(coach, a).andExpect(status().isOk())
			.andExpect(jsonPath("$.ingredients[0].foodDeleted").value(true))
			.andExpect(jsonPath("$.ingredients[0].kcal").value(200.0))
			.andExpect(jsonPath("$.ingredients[1].foodDeleted").value(false));
		putRecipe(coach, a, recipeBody("A", grams(gone.getId(), "100"), grams(keep.getId(), "100"))).andExpect(status().isOk());
		createRecipe(coach, recipeBody("B", grams(gone.getId(), "100"))).andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[0].code").value("FOOD_NOT_ALLOWED"));
		putRecipe(coach, a, recipeBody("A", grams(gone.getId(), "100"), grams(gone.getId(), "50"))).andExpect(status().isOk());
	}

	@Test
	void deletedRecipeAlsoRecalculated() throws Exception {
		AppUser coach = coach();
		Food oats = food(coach, "Oats", "389.0", null, null);
		String id = createdRecipe(coach, recipeBody("Porridge", grams(oats.getId(), "80")));
		mockMvc.perform(delete("/api/v1/recipes/" + id).header(HttpHeaders.AUTHORIZATION, fixtures.bearer(coach)))
			.andExpect(status().isNoContent());

		putFood(coach, oats.getId(), foodBody("Oats", "400.0", null, "null")).andExpect(status().isOk());

		assertEquals(new BigDecimal("320.0"), jdbc.queryForObject("SELECT kcal FROM recipe_ingredient", BigDecimal.class));
		assertEquals(new BigDecimal("320.0"), jdbc.queryForObject("SELECT kcal FROM recipe", BigDecimal.class));
	}

}
