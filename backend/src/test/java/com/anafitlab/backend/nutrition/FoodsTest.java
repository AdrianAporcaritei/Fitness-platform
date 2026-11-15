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
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.TestFixtures;

class FoodsTest extends IntegrationTestBase {

	@Autowired
	MockMvc mockMvc;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	FoodRepository foods;

	@Autowired
	JdbcTemplate jdbc;

	@BeforeEach
	void withoutLibrary() {
		jdbc.update("DELETE FROM food WHERE source = 'SYSTEM'");
	}

	private AppUser coach(String email) {
		return fixtures.user(Role.COACH, UserStatus.ACTIVE, email);
	}

	private AppUser client(String email) {
		return fixtures.user(Role.CLIENT, UserStatus.ACTIVE, email);
	}

	private Food food(AppUser owner, String name) {
		Food f = new Food();
		f.setOwnerId(owner.getId());
		f.setSource(owner.getRole() == Role.COACH ? FoodSource.COACH : FoodSource.CLIENT);
		f.setName(name);
		f.setKcal100g(new BigDecimal("100.0"));
		f.setProtein100g(new BigDecimal("10.0"));
		f.setCarbs100g(new BigDecimal("10.0"));
		f.setFat100g(new BigDecimal("1.0"));
		return foods.saveAndFlush(f);
	}

	private static String body(String name) {
		return "{\"name\":\"" + name + "\",\"kcal100g\":100,\"protein100g\":10,\"carbs100g\":10,\"fat100g\":1}";
	}

	private ResultActions list(AppUser actor, String... params) throws Exception {
		MockHttpServletRequestBuilder request = get("/api/v1/foods").header(HttpHeaders.AUTHORIZATION,
				fixtures.bearer(actor));
		for (int i = 0; i < params.length; i += 2) {
			request.param(params[i], params[i + 1]);
		}
		return mockMvc.perform(request);
	}

	private ResultActions create(AppUser actor, String json) throws Exception {
		return mockMvc.perform(post("/api/v1/foods").header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor))
			.contentType(MediaType.APPLICATION_JSON)
			.content(json));
	}

	private ResultActions update(AppUser actor, Object id, String json) throws Exception {
		return mockMvc.perform(put("/api/v1/foods/" + id).header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor))
			.contentType(MediaType.APPLICATION_JSON)
			.content(json));
	}

	private ResultActions remove(AppUser actor, Object id) throws Exception {
		return mockMvc
			.perform(delete("/api/v1/foods/" + id).header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor)));
	}

	private void assertFieldCode(ResultActions result, String field, String code) throws Exception {
		result.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("VALIDATION_FAILED"))
			.andExpect(jsonPath("$.errors[?(@.field=='" + field + "')].code").value(hasItem(code)));
	}

	@Test
	void requiresAuthentication() throws Exception {
		mockMvc.perform(get("/api/v1/foods")).andExpect(status().isUnauthorized());
	}

	@Test
	void adminForbidden() throws Exception {
		AppUser admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "ad@x.test");
		list(admin).andExpect(status().isForbidden());
		create(admin, body("Oats")).andExpect(status().isForbidden());
	}

	@Test
	void coachCreatesFood() throws Exception {
		AppUser coach = coach("c@x.test");
		create(coach, "{\"name\":\"  Oats \",\"kcal100g\":370,\"protein100g\":13,\"carbs100g\":60,\"fat100g\":7,"
				+ "\"fibre100g\":10,\"portionName\":\"cup\",\"portionG\":80}")
			.andExpect(status().isCreated())
			.andExpect(jsonPath("$.name").value("Oats"))
			.andExpect(jsonPath("$.kcal100g").value(370.0))
			.andExpect(jsonPath("$.fibre100g").value(10.0))
			.andExpect(jsonPath("$.portionName").value("cup"))
			.andExpect(jsonPath("$.portionG").value(80.0))
			.andExpect(jsonPath("$.owner").value("OWN"));
		assertEquals("COACH", jdbc.queryForObject("SELECT source FROM food WHERE owner_id = ?", String.class,
				coach.getId()));
	}

	@Test
	void clientCreatesFood() throws Exception {
		AppUser client = client("cl@x.test");
		create(client, body("Apple")).andExpect(status().isCreated()).andExpect(jsonPath("$.owner").value("OWN"));
		assertEquals("CLIENT", jdbc.queryForObject("SELECT source FROM food WHERE owner_id = ?", String.class,
				client.getId()));
	}

	@Test
	void roundsToOneDecimal() throws Exception {
		AppUser coach = coach("c@x.test");
		create(coach, "{\"name\":\"X\",\"kcal100g\":100,\"protein100g\":12.85,\"carbs100g\":10,\"fat100g\":1}")
			.andExpect(status().isCreated())
			.andExpect(jsonPath("$.protein100g").value(12.9));
		assertEquals(0, new BigDecimal("12.9")
			.compareTo(jdbc.queryForObject("SELECT protein_100g FROM food", BigDecimal.class)));
	}

	@Test
	void validationCodes() throws Exception {
		AppUser coach = coach("c@x.test");
		assertFieldCode(create(coach, body("   ")), "name", "REQUIRED");
		assertFieldCode(create(coach, body("a".repeat(121))), "name", "TOO_LONG");
		assertFieldCode(create(coach,
				"{\"name\":\"X\",\"kcal100g\":900.1,\"protein100g\":10,\"carbs100g\":10,\"fat100g\":1}"),
				"kcal100g", "OUT_OF_RANGE");
		assertFieldCode(create(coach, "{\"name\":\"X\",\"kcal100g\":100,\"protein100g\":10,\"carbs100g\":10}"),
				"fat100g", "REQUIRED");
		assertFieldCode(create(coach,
				"{\"name\":\"X\",\"kcal100g\":100,\"protein100g\":10,\"carbs100g\":10,\"fat100g\":1,\"portionName\":\"cup\"}"),
				"portionG", "REQUIRED");
		assertFieldCode(create(coach,
				"{\"name\":\"X\",\"kcal100g\":100,\"protein100g\":10,\"carbs100g\":10,\"fat100g\":1,\"portionG\":50}"),
				"portionName", "REQUIRED");
	}

	@Test
	void macrosOver100Refused() throws Exception {
		AppUser coach = coach("c@x.test");
		assertFieldCode(create(coach,
				"{\"name\":\"X\",\"kcal100g\":100,\"protein100g\":60,\"carbs100g\":30,\"fat100g\":15}"),
				"fat100g", "MACROS_OVER_100");
	}

	@Test
	void clientSeesOwnAndCoachFoods() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser other = coach("o@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		food(client, "Mine");
		food(coach, "Coach food");
		food(other, "Other coach food");
		list(client).andExpect(status().isOk())
			.andExpect(jsonPath("$.items", hasSize(2)))
			.andExpect(jsonPath("$.items[?(@.name=='Mine')].owner").value(contains("OWN")))
			.andExpect(jsonPath("$.items[?(@.name=='Coach food')].owner").value(contains("COACH")));
	}

	@Test
	void pausedCoachFoodsStillVisible() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.PAUSED);
		food(coach, "Coach food");
		list(client).andExpect(jsonPath("$.items[*].name", contains("Coach food")));
	}

	@Test
	void endedRelationshipHidesCoachFoods() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.ENDED);
		food(coach, "Coach food");
		list(client).andExpect(jsonPath("$.items", hasSize(0)));
	}

	@Test
	void scopeMineReturnsOnlyOwn() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		food(client, "Mine");
		food(coach, "Coach food");
		list(client, "scope", "MINE").andExpect(jsonPath("$.items[*].name", contains("Mine")));
	}

	@Test
	void coachSeesOwnFoods() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		food(coach, "Coach food");
		food(client, "Client food");
		list(coach).andExpect(jsonPath("$.items[*].name", contains("Coach food")));
	}

	@Test
	void coachWithClientIdSeesClientFoods() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		food(coach, "Coach food");
		food(client, "Client food");
		list(coach, "clientId", client.getId().toString()).andExpect(jsonPath("$.items", hasSize(2)))
			.andExpect(jsonPath("$.items[?(@.name=='Client food')].owner").value(contains("CLIENT")))
			.andExpect(jsonPath("$.items[?(@.name=='Coach food')].owner").value(contains("OWN")));
		list(coach, "clientId", client.getId().toString(), "scope", "MINE")
			.andExpect(jsonPath("$.items[*].name", contains("Coach food")));
	}

	@Test
	void endedCoachCannotListClientFoods() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.ENDED);
		list(coach, "clientId", client.getId().toString()).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("CLIENT_NOT_FOUND"));
	}

	@Test
	void strangerCoachCannotListClientFoods() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser stranger = coach("s@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		list(stranger, "clientId", client.getId().toString()).andExpect(status().isNotFound());
	}

	@Test
	void searchIsCaseInsensitiveContains() throws Exception {
		AppUser coach = coach("c@x.test");
		food(coach, "Rolled oats");
		food(coach, "Rice");
		list(coach, "q", "OAT").andExpect(jsonPath("$.items[*].name", contains("Rolled oats")));
	}

	@Test
	void searchEscapesLikeCharacters() throws Exception {
		AppUser coach = coach("c@x.test");
		food(coach, "Cocoa 50%");
		food(coach, "Cocoa 500");
		list(coach, "q", "50%").andExpect(jsonPath("$.items[*].name", contains("Cocoa 50%")));
	}

	@Test
	void orderNewestFirstWithoutQuery() throws Exception {
		AppUser coach = coach("c@x.test");
		food(coach, "First");
		food(coach, "Second");
		food(coach, "Third");
		list(coach).andExpect(jsonPath("$.items[*].name", contains("Third", "Second", "First")));
	}

	@Test
	void orderByNameWithQuery() throws Exception {
		AppUser coach = coach("c@x.test");
		food(coach, "b item");
		food(coach, "C item");
		food(coach, "A item");
		list(coach, "q", "item").andExpect(jsonPath("$.items[*].name", contains("A item", "b item", "C item")));
	}

	@Test
	void pagination() throws Exception {
		AppUser coach = coach("c@x.test");
		for (int i = 0; i < 25; i++) {
			food(coach, "Food " + i);
		}
		list(coach, "size", "20").andExpect(jsonPath("$.items", hasSize(20)))
			.andExpect(jsonPath("$.totalItems").value(25))
			.andExpect(jsonPath("$.totalPages").value(2));
		list(coach, "size", "20", "page", "1").andExpect(jsonPath("$.items", hasSize(5)));
	}

	@Test
	void onlyOwnerUpdates() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser other = coach("o@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		Food f = food(coach, "Coach food");
		update(client, f.getId(), body("Hacked")).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("FOOD_NOT_FOUND"));
		update(other, f.getId(), body("Hacked")).andExpect(status().isNotFound());
		update(coach, UUID.randomUUID(), body("Hacked")).andExpect(status().isNotFound());
	}

	@Test
	void ownerUpdates() throws Exception {
		AppUser coach = coach("c@x.test");
		Food f = food(coach, "Old");
		update(coach, f.getId(), body("New")).andExpect(status().isOk())
			.andExpect(jsonPath("$.name").value("New"))
			.andExpect(jsonPath("$.owner").value("OWN"));
		assertEquals("New", jdbc.queryForObject("SELECT name FROM food", String.class));
	}

	@Test
	void coachDeleteIsSoft() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		Food f = food(coach, "Coach food");
		remove(coach, f.getId()).andExpect(status().isNoContent());
		assertEquals(1, jdbc.queryForObject("SELECT count(*) FROM food WHERE id = ? AND deleted_at IS NOT NULL",
				Integer.class, f.getId()));
		list(coach).andExpect(jsonPath("$.items[*].name", not(hasItem("Coach food"))));
		list(client).andExpect(jsonPath("$.items[*].name", not(hasItem("Coach food"))));
		update(coach, f.getId(), body("X")).andExpect(status().isNotFound());
		remove(coach, f.getId()).andExpect(status().isNotFound());
	}

	@Test
	void clientDeleteIsHard() throws Exception {
		AppUser client = client("cl@x.test");
		Food f = food(client, "Mine");
		remove(client, f.getId()).andExpect(status().isNoContent());
		assertEquals(0, jdbc.queryForObject("SELECT count(*) FROM food WHERE id = ?", Integer.class, f.getId()));
	}

	@Test
	void clientFoodInMealPlanIsInUse() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		Food direct = food(client, "Direct");
		Food nested = food(client, "Nested");
		UUID plan = jdbc.queryForObject("""
				INSERT INTO meal_plan (coach_id, name, cycle_days) VALUES (?, 'T', 1) RETURNING id
				""", UUID.class, coach.getId());
		UUID day = jdbc.queryForObject(
				"INSERT INTO meal_plan_day (meal_plan_id, day_index) VALUES (?, 0) RETURNING id", UUID.class, plan);
		UUID meal = jdbc.queryForObject(
				"INSERT INTO meal (meal_plan_day_id, meal_type, position) VALUES (?, 'LUNCH', 1) RETURNING id",
				UUID.class, day);
		jdbc.update("""
				INSERT INTO meal_item (meal_id, kind, position, food_id, quantity_g, kcal, protein_g, carbs_g, fat_g, fibre_g)
				VALUES (?, 'FOOD', 1, ?, 100, 0, 0, 0, 0, 0)
				""", meal, direct.getId());
		remove(client, direct.getId()).andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("FOOD_IN_USE"));
		assertEquals(1, jdbc.queryForObject("SELECT count(*) FROM food WHERE id = ?", Integer.class, direct.getId()));

		UUID recipe = jdbc.queryForObject("""
				INSERT INTO recipe (owner_id, title, language, servings, visibility, kcal, protein_g, carbs_g, fat_g, fibre_g)
				VALUES (?, 'R', 'en', 1, 'PRIVATE', 0, 0, 0, 0, 0) RETURNING id
				""", UUID.class, coach.getId());
		UUID item = jdbc.queryForObject("""
				INSERT INTO meal_item (meal_id, kind, position, recipe_id, servings, kcal, protein_g, carbs_g, fat_g, fibre_g)
				VALUES (?, 'RECIPE', 2, ?, 1, 0, 0, 0, 0, 0) RETURNING id
				""", UUID.class, meal, recipe);
		jdbc.update("""
				INSERT INTO meal_item_ingredient (meal_item_id, food_id, quantity_g, kcal, protein_g, carbs_g, fat_g, fibre_g, position)
				VALUES (?, ?, 50, 0, 0, 0, 0, 0, 1)
				""", item, nested.getId());
		remove(client, nested.getId()).andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("FOOD_IN_USE"));
		assertEquals(1, jdbc.queryForObject("SELECT count(*) FROM food WHERE id = ?", Integer.class, nested.getId()));
	}

	@Test
	void clientCannotDeleteCoachFood() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		Food f = food(coach, "Coach food");
		remove(client, f.getId()).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("FOOD_NOT_FOUND"));
	}

	@Test
	void coachCannotModifyLinkedClientFood() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		Food f = food(client, "Client food");
		update(coach, f.getId(), body("Hacked")).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("FOOD_NOT_FOUND"));
		remove(coach, f.getId()).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("FOOD_NOT_FOUND"));
		assertEquals("Client food", jdbc.queryForObject("SELECT name FROM food WHERE id = ?", String.class, f.getId()));
	}

}
