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
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.MutableClock;
import com.anafitlab.backend.support.TestFixtures;

import tools.jackson.databind.ObjectMapper;

class ClientMealItemEditsTest extends IntegrationTestBase {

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

	// ---- patch

	@Test
	void clientAndCoachEditSemantics() throws Exception {
		Food b = food(coach, "B", "250.0");
		Food mine = food(client, "Mine", "100.0");
		String plan = planToday(client, grams(b.getId(), "150"));
		UUID item = itemId(plan, 0, 1);

		// The client's change keeps the planned grams; values are snapshotted: 120 g x 250 / 100 = 300.
		patchItem(client, client, item, "{\"quantityG\":120}").andExpect(status().isOk())
			.andExpect(jsonPath("$.date").value(TODAY))
			.andExpect(jsonPath("$.meals[0].items[0].quantityG").value(120.0))
			.andExpect(jsonPath("$.meals[0].items[0].originalQuantityG").value(150.0))
			.andExpect(jsonPath("$.meals[0].items[0].addedByClient").value(false))
			.andExpect(jsonPath("$.meals[0].items[0].nutrients.kcal").value(300.0))
			.andExpect(jsonPath("$.meals[0].items[0].nutrients.proteinG").value(12.0))
			.andExpect(jsonPath("$.totals.kcal").value(300.0));
		assertThat(jdbc.queryForObject("SELECT modified_by FROM meal_item WHERE id = ?", UUID.class, item))
			.isEqualTo(client.getId());
		assertThat(jdbc.queryForObject("SELECT modified_at FROM meal_item WHERE id = ?", java.sql.Timestamp.class,
				item).toInstant()).isEqualTo(NOW);

		// The coach's change moves both.
		patchItem(coach, client, item, "{\"quantityG\":130}").andExpect(status().isOk())
			.andExpect(jsonPath("$.meals[0].items[0].quantityG").value(130.0))
			.andExpect(jsonPath("$.meals[0].items[0].originalQuantityG").value(130.0))
			.andExpect(jsonPath("$.meals[0].items[0].nutrients.kcal").value(325.0));
		assertThat(jdbc.queryForObject("SELECT modified_by FROM meal_item WHERE id = ?", UUID.class, item))
			.isEqualTo(coach.getId());

		// A coach change on a client-added item changes only the current values.
		UUID added = itemAt(addItem(client, client, mealId(plan, 0), grams(mine.getId(), "50"))
			.andExpect(status().isCreated()), 1);
		patchItem(coach, client, added, "{\"quantityG\":80}").andExpect(status().isOk())
			.andExpect(jsonPath("$.meals[0].items[1].quantityG").value(80.0))
			.andExpect(jsonPath("$.meals[0].items[1].nutrients.kcal").value(80.0))
			.andExpect(jsonPath("$.meals[0].items[1].addedByClient").value(true))
			.andExpect(jsonPath("$.meals[0].items[1].originalQuantityG").value(nullValue()));
	}

	@Test
	void patchPortionsAndValidation() throws Exception {
		Food plain = food(coach, "Plain", "100.0");
		Food egg = food(coach, "Egg", "140.0", "50");
		Food a = food(coach, "A", "100.0");
		String recipeId = recipe(coach, "PRIVATE", a, "80", plain, "40");
		String plan = planToday(client, grams(plain.getId(), "100"), grams(egg.getId(), "100"),
				servings(recipeId, "2"));
		UUID plainItem = itemId(plan, 0, 1);
		UUID eggItem = itemId(plan, 0, 2);
		UUID recipeItem = itemId(plan, 0, 3);

		assertFieldCode(patchItem(client, client, plainItem, "{\"portionCount\":2}"), "portionCount", "NO_PORTION");
		patchItem(client, client, eggItem, "{\"portionCount\":1.5}").andExpect(status().isOk())
			.andExpect(jsonPath("$.meals[0].items[1].quantityG").value(75.0))
			.andExpect(jsonPath("$.meals[0].items[1].portionCount").value(1.5))
			.andExpect(jsonPath("$.meals[0].items[1].nutrients.kcal").value(105.0))
			.andExpect(jsonPath("$.meals[0].items[1].originalQuantityG").value(100.0))
			.andExpect(jsonPath("$.meals[0].items[1].originalPortionCount").value(nullValue()));
		// Grams clear the portions; a coach's portions become the planned ones.
		patchItem(client, client, eggItem, "{\"quantityG\":60}").andExpect(status().isOk())
			.andExpect(jsonPath("$.meals[0].items[1].portionCount").value(nullValue()));
		patchItem(coach, client, eggItem, "{\"portionCount\":2}").andExpect(status().isOk())
			.andExpect(jsonPath("$.meals[0].items[1].quantityG").value(100.0))
			.andExpect(jsonPath("$.meals[0].items[1].originalQuantityG").value(100.0))
			.andExpect(jsonPath("$.meals[0].items[1].originalPortionCount").value(2.0));

		assertFieldCode(patchItem(client, client, plainItem, "{\"quantityG\":100,\"portionCount\":1}"), "quantityG",
				"ONE_FIELD");
		assertFieldCode(patchItem(client, client, plainItem, "{}"), "quantityG", "ONE_FIELD");
		assertFieldCode(patchItem(client, client, plainItem, "{\"quantityG\":null}"), "quantityG", "ONE_FIELD");
		// An explicit null counts as absent.
		patchItem(client, client, plainItem, "{\"quantityG\":90,\"servings\":null,\"removed\":null}")
			.andExpect(status().isOk())
			.andExpect(jsonPath("$.meals[0].items[0].quantityG").value(90.0));
		assertFieldCode(patchItem(client, client, plainItem, "{\"servings\":1}"), "servings", "NOT_ALLOWED");
		assertFieldCode(patchItem(client, client, plainItem, "{\"quantityG\":0}"), "quantityG", "OUT_OF_RANGE");
		assertFieldCode(patchItem(client, client, plainItem, "{\"quantityG\":5001}"), "quantityG", "OUT_OF_RANGE");
		assertFieldCode(patchItem(client, client, recipeItem, "{\"quantityG\":100}"), "quantityG", "NOT_ALLOWED");
		assertFieldCode(patchItem(client, client, recipeItem, "{\"portionCount\":1}"), "portionCount",
				"NOT_ALLOWED");
		assertFieldCode(patchItem(client, client, recipeItem, "{\"servings\":0.2}"), "servings", "OUT_OF_RANGE");
		assertCode(patchItem(client, client, plainItem, "{\"quantityG\":\"x\"}"), 400, "MALFORMED_REQUEST");
	}

	@Test
	void servingsRescaleSkipsRemoved() throws Exception {
		Food a = food(coach, "A", "100.0");
		Food b = food(coach, "B", "250.0");
		String recipeId = recipe(coach, "PRIVATE", a, "80", b, "200");
		String plan = planToday(client, servings(recipeId, "2"));
		UUID item = itemId(plan, 0, 1);
		// No endpoint can remove an ingredient yet: B is removed and A carries portions, by JDBC.
		jdbc.update("UPDATE meal_item_ingredient SET is_removed = true WHERE meal_item_id = ? AND food_id = ?", item,
				b.getId());
		jdbc.update("UPDATE meal_item_ingredient SET portion_count = 1 WHERE meal_item_id = ? AND food_id = ?", item,
				a.getId());

		// A: 80 x 3 / 2 = 120 g, 120 kcal; B keeps 200 g and stays out of the item's values.
		patchItem(client, client, item, "{\"servings\":3}").andExpect(status().isOk())
			.andExpect(jsonPath("$.meals[0].items[0].servings").value(3.0))
			.andExpect(jsonPath("$.meals[0].items[0].originalServings").value(2.0))
			.andExpect(jsonPath("$.meals[0].items[0].ingredients[0].quantityG").value(120.0))
			.andExpect(jsonPath("$.meals[0].items[0].ingredients[0].portionCount").value(nullValue()))
			.andExpect(jsonPath("$.meals[0].items[0].ingredients[0].originalQuantityG").value(80.0))
			.andExpect(jsonPath("$.meals[0].items[0].ingredients[0].nutrients.kcal").value(120.0))
			.andExpect(jsonPath("$.meals[0].items[0].ingredients[1].quantityG").value(200.0))
			.andExpect(jsonPath("$.meals[0].items[0].ingredients[1].removed").value(true))
			.andExpect(jsonPath("$.meals[0].items[0].ingredients[1].originalQuantityG").value(200.0))
			.andExpect(jsonPath("$.meals[0].items[0].nutrients.kcal").value(120.0))
			.andExpect(jsonPath("$.meals[0].items[0].nutrients.proteinG").value(12.0))
			.andExpect(jsonPath("$.totals.kcal").value(120.0));

		// The coach's change also moves the planned servings and the rescaled ingredients' planned grams.
		patchItem(coach, client, item, "{\"servings\":1}").andExpect(status().isOk())
			.andExpect(jsonPath("$.meals[0].items[0].servings").value(1.0))
			.andExpect(jsonPath("$.meals[0].items[0].originalServings").value(1.0))
			.andExpect(jsonPath("$.meals[0].items[0].ingredients[0].quantityG").value(40.0))
			.andExpect(jsonPath("$.meals[0].items[0].ingredients[0].originalQuantityG").value(40.0))
			.andExpect(jsonPath("$.meals[0].items[0].ingredients[1].quantityG").value(200.0))
			.andExpect(jsonPath("$.meals[0].items[0].ingredients[1].originalQuantityG").value(200.0))
			.andExpect(jsonPath("$.meals[0].items[0].nutrients.kcal").value(40.0));
		assertThat(jdbc.queryForObject(
				"SELECT modified_by FROM meal_item_ingredient WHERE meal_item_id = ? AND food_id = ?", UUID.class, item,
				a.getId()))
			.isEqualTo(coach.getId());
	}

	@Test
	void removeAndRestore() throws Exception {
		Food a = food(coach, "A", "100.0");
		Food b = food(coach, "B", "250.0");
		Food mine = food(client, "Mine", "100.0");
		String plan = planToday(client, grams(a.getId(), "150"), grams(b.getId(), "100"));
		UUID item = itemId(plan, 0, 1);
		day(client, TODAY).andExpect(jsonPath("$.totals.kcal").value(400.0));

		patchItem(client, client, item, "{\"removed\":true}").andExpect(status().isOk())
			.andExpect(jsonPath("$.meals[0].items[0].removed").value(true))
			.andExpect(jsonPath("$.meals[0].totals.kcal").value(250.0))
			.andExpect(jsonPath("$.totals.kcal").value(250.0));
		patchItem(client, client, item, "{\"removed\":false}").andExpect(status().isOk())
			.andExpect(jsonPath("$.meals[0].items[0].removed").value(false))
			.andExpect(jsonPath("$.totals.kcal").value(400.0));

		UUID added = itemAt(addItem(client, client, mealId(plan, 0), grams(mine.getId(), "50"))
			.andExpect(status().isCreated()), 2);
		assertFieldCode(patchItem(client, client, added, "{\"removed\":true}"), "removed", "NOT_ALLOWED");
		assertFieldCode(patchItem(coach, client, item, "{\"removed\":true}"), "removed", "NOT_ALLOWED");
		assertFieldCode(patchItem(coach, client, added, "{\"removed\":false}"), "removed", "NOT_ALLOWED");
	}

	// ---- add

	@Test
	void addItems() throws Exception {
		Food a = food(coach, "A", "100.0");
		Food b = food(coach, "B", "250.0");
		Food mine = food(client, "Mine", "200.0");
		AppUser otherCoach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach2@x.test");
		Food foreign = food(otherCoach, "Foreign", "100.0");
		UUID library = jdbc.queryForObject("SELECT id FROM food WHERE source = 'SYSTEM' LIMIT 1", UUID.class);
		String shared = recipe(coach, "SHARED_WITH_CLIENTS", a, "80", b, "200");
		String hidden = recipe(coach, "PRIVATE", a, "80", b, "200");
		String plan = planToday(client, grams(a.getId(), "150"));
		UUID meal = mealId(plan, 0);

		addItem(client, client, meal, grams(mine.getId(), "50")).andExpect(status().isCreated())
			.andExpect(jsonPath("$.meals[0].items", hasSize(2)))
			.andExpect(jsonPath("$.meals[0].items[1].foodId").value(mine.getId().toString()))
			.andExpect(jsonPath("$.meals[0].items[1].quantityG").value(50.0))
			.andExpect(jsonPath("$.meals[0].items[1].nutrients.kcal").value(100.0))
			.andExpect(jsonPath("$.meals[0].items[1].addedByClient").value(true))
			.andExpect(jsonPath("$.meals[0].items[1].originalQuantityG").value(nullValue()));
		addItem(client, client, meal, "{\"kind\":\"FOOD\",\"foodId\":\"" + library + "\",\"quantityG\":100}")
			.andExpect(status().isCreated())
			.andExpect(jsonPath("$.meals[0].items[2].foodId").value(library.toString()))
			.andExpect(jsonPath("$.meals[0].items[2].addedByClient").value(true));
		// 1 serving of 2: A 40 g (40 kcal), B 100 g (250 kcal).
		addItem(client, client, meal, servings(shared, "1")).andExpect(status().isCreated())
			.andExpect(jsonPath("$.meals[0].items[3].kind").value("RECIPE"))
			.andExpect(jsonPath("$.meals[0].items[3].servings").value(1.0))
			.andExpect(jsonPath("$.meals[0].items[3].originalServings").value(nullValue()))
			.andExpect(jsonPath("$.meals[0].items[3].addedByClient").value(true))
			.andExpect(jsonPath("$.meals[0].items[3].nutrients.kcal").value(290.0))
			.andExpect(jsonPath("$.meals[0].items[3].ingredients", hasSize(2)))
			.andExpect(jsonPath("$.meals[0].items[3].ingredients[0].quantityG").value(40.0))
			.andExpect(jsonPath("$.meals[0].items[3].ingredients[0].addedByClient").value(true))
			.andExpect(jsonPath("$.meals[0].items[3].ingredients[0].originalQuantityG").value(nullValue()));

		assertFieldCode(addItem(client, client, meal, servings(hidden, "1")), "recipeId", "RECIPE_NOT_ALLOWED");
		assertFieldCode(addItem(client, client, meal, grams(foreign.getId(), "50")), "foodId", "FOOD_NOT_ALLOWED");
		assertFieldCode(addItem(client, client, meal, grams(UUID.randomUUID(), "50")), "foodId", "FOOD_NOT_ALLOWED");
		assertFieldCode(addItem(coach, client, meal, servings(UUID.randomUUID(), "1")), "recipeId",
				"RECIPE_NOT_ALLOWED");
		assertFieldCode(addItem(client, client, meal, "{\"kind\":\"FOOD\",\"foodId\":\"" + a.getId() + "\"}"),
				"quantityG", "REQUIRED");
		assertFieldCode(addItem(client, client, meal, "{\"kind\":\"FOOD\",\"foodId\":\"" + a.getId()
				+ "\",\"quantityG\":10,\"servings\":1}"), "servings", "NOT_ALLOWED");
		// A deleted coach food can no longer be added.
		jdbc.update("UPDATE food SET deleted_at = now() WHERE id = ?", b.getId());
		assertFieldCode(addItem(coach, client, meal, grams(b.getId(), "50")), "foodId", "FOOD_NOT_ALLOWED");

		// The coach's item is part of the plan; the coach may also use a private recipe.
		addItem(coach, client, meal, grams(a.getId(), "60")).andExpect(status().isCreated())
			.andExpect(jsonPath("$.meals[0].items", hasSize(5)))
			.andExpect(jsonPath("$.meals[0].items[4].addedByClient").value(false))
			.andExpect(jsonPath("$.meals[0].items[4].quantityG").value(60.0))
			.andExpect(jsonPath("$.meals[0].items[4].originalQuantityG").value(60.0));
		jdbc.update("UPDATE food SET deleted_at = null WHERE id = ?", b.getId());
		addItem(coach, client, meal, servings(hidden, "2")).andExpect(status().isCreated())
			.andExpect(jsonPath("$.meals[0].items[5].originalServings").value(2.0))
			.andExpect(jsonPath("$.meals[0].items[5].ingredients[1].addedByClient").value(false))
			.andExpect(jsonPath("$.meals[0].items[5].ingredients[1].originalQuantityG").value(200.0));
		assertThat(jdbc.queryForObject("SELECT max(position) FROM meal_item WHERE meal_id = ?", Integer.class, meal))
			.isEqualTo(6);

		// Removed items count towards the 30.
		jdbc.update("""
				INSERT INTO meal_item (id, meal_id, kind, position, food_id, quantity_g, kcal, protein_g, carbs_g, fat_g,
				fibre_g, added_by_client, is_removed)
				SELECT gen_random_uuid(), ?, 'FOOD', 100 + n, ?, 10, 10, 1, 2, 0.5, 0, false, true
				FROM generate_series(1, 24) AS n""", meal, a.getId());
		assertFieldCode(addItem(client, client, meal, grams(mine.getId(), "50")), "items", "TOO_MANY");
	}

	// ---- delete

	@Test
	void deleteItems() throws Exception {
		Food a = food(coach, "A", "100.0");
		Food mine = food(client, "Mine", "100.0");
		String plan = planToday(client, grams(a.getId(), "150"), grams(a.getId(), "50"));
		UUID planned = itemId(plan, 0, 1);
		UUID added = itemAt(addItem(client, client, mealId(plan, 0), grams(mine.getId(), "50"))
			.andExpect(status().isCreated()), 2);

		deleteItem(client, client, added).andExpect(status().isOk())
			.andExpect(jsonPath("$.meals[0].items", hasSize(2)))
			.andExpect(jsonPath("$.totals.kcal").value(200.0));
		assertCode(deleteItem(client, client, planned), 409, "MEAL_ITEM_PLANNED");
		deleteItem(coach, client, planned).andExpect(status().isOk())
			.andExpect(jsonPath("$.meals[0].items", hasSize(1)))
			.andExpect(jsonPath("$.meals[0].items[0].quantityG").value(50.0))
			.andExpect(jsonPath("$.totals.kcal").value(50.0));
		assertCode(deleteItem(coach, client, planned), 404, "MEAL_ITEM_NOT_FOUND");
	}

	// ---- access and windows

	@Test
	void editWindowsUseClientTimezone() throws Exception {
		Food a = food(coach, "A", "100.0");
		jdbc.update("UPDATE app_user SET timezone = 'Pacific/Auckland' WHERE id = ?", client.getId());
		String t = template(coach, 1);
		saveDay(coach, t, 0, grams(a.getId(), "150"));
		clock.set(Instant.parse("2026-11-10T09:00:00Z"));
		String plan = assigned(coach, t, client, "2026-11-10", 12);
		// UTC is on 2026-11-17, the client already on 2026-11-18.
		clock.set(Instant.parse("2026-11-17T12:00:00Z"));
		UUID day16 = itemId(plan, 6, 1);
		UUID day17 = itemId(plan, 7, 1);
		UUID day18 = itemId(plan, 8, 1);

		patchItem(client, client, day17, "{\"quantityG\":100}").andExpect(status().isOk())
			.andExpect(jsonPath("$.date").value("2026-11-17"));
		assertCode(patchItem(client, client, day16, "{\"quantityG\":100}"), 409, "DAY_LOCKED");
		assertCode(addItem(client, client, mealId(plan, 6), grams(a.getId(), "10")), 409, "DAY_LOCKED");
		assertCode(deleteItem(client, client, day16), 409, "DAY_LOCKED");

		patchItem(coach, client, day18, "{\"quantityG\":100}").andExpect(status().isOk());
		assertCode(patchItem(coach, client, day17, "{\"quantityG\":100}"), 409, "DAY_LOCKED");
		assertCode(addItem(coach, client, mealId(plan, 7), grams(a.getId(), "10")), 409, "DAY_LOCKED");
		assertCode(deleteItem(coach, client, day17), 409, "DAY_LOCKED");
		addItem(coach, client, mealId(plan, 8), grams(a.getId(), "10")).andExpect(status().isCreated());
	}

	@Test
	void writeAccessRules() throws Exception {
		Food a = food(coach, "A", "100.0");
		String plan = planToday(client, grams(a.getId(), "150"));
		UUID item = itemId(plan, 0, 1);
		UUID meal = mealId(plan, 0);

		AppUser admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "admin@x.test");
		assertCode(patchItem(admin, client, item, "{\"quantityG\":100}"), 403, "FORBIDDEN");
		assertCode(addItem(admin, client, meal, grams(a.getId(), "10")), 403, "FORBIDDEN");
		assertCode(deleteItem(admin, client, item), 403, "FORBIDDEN");

		// Another client's item, through either client's path.
		AppUser other = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "other@x.test");
		fixtures.link(coach, other, RelationshipStatus.ACTIVE);
		String otherPlan = planToday(other, grams(a.getId(), "150"));
		UUID otherItem = itemId(otherPlan, 0, 1);
		assertCode(patchItem(client, client, otherItem, "{\"quantityG\":100}"), 404, "MEAL_ITEM_NOT_FOUND");
		assertCode(patchItem(coach, client, otherItem, "{\"quantityG\":100}"), 404, "MEAL_ITEM_NOT_FOUND");
		assertCode(deleteItem(coach, client, otherItem), 404, "MEAL_ITEM_NOT_FOUND");
		assertCode(addItem(coach, client, mealId(otherPlan, 0), grams(a.getId(), "10")), 404, "MEAL_NOT_FOUND");
		assertCode(patchItem(client, other, otherItem, "{\"quantityG\":100}"), 404, "CLIENT_NOT_FOUND");
		AppUser stranger = fixtures.user(Role.COACH, UserStatus.ACTIVE, "stranger@x.test");
		assertCode(patchItem(stranger, client, item, "{\"quantityG\":100}"), 404, "CLIENT_NOT_FOUND");

		// PAUSED: the client gets RELATIONSHIP_NOT_ACTIVE, the coach has no write access at all.
		jdbc.update("UPDATE coach_client SET status = 'PAUSED' WHERE client_id = ?", client.getId());
		assertCode(patchItem(client, client, item, "{\"quantityG\":100}"), 409, "RELATIONSHIP_NOT_ACTIVE");
		assertCode(addItem(client, client, meal, grams(a.getId(), "10")), 409, "RELATIONSHIP_NOT_ACTIVE");
		assertCode(deleteItem(client, client, item), 409, "RELATIONSHIP_NOT_ACTIVE");
		assertCode(patchItem(coach, client, item, "{\"quantityG\":100}"), 404, "CLIENT_NOT_FOUND");
		assertCode(addItem(coach, client, meal, grams(a.getId(), "10")), 404, "CLIENT_NOT_FOUND");
		day(client, TODAY).andExpect(jsonPath("$.editable").value(false));

		// A previous coach's plan stays read-only for the client; the new coach does not see it.
		jdbc.update("UPDATE coach_client SET status = 'ENDED', ended_at = now() WHERE client_id = ?",
				client.getId());
		AppUser newCoach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach3@x.test");
		fixtures.link(newCoach, client, RelationshipStatus.ACTIVE);
		assertCode(patchItem(client, client, item, "{\"quantityG\":100}"), 409, "RELATIONSHIP_NOT_ACTIVE");
		assertCode(patchItem(newCoach, client, item, "{\"quantityG\":100}"), 404, "MEAL_ITEM_NOT_FOUND");
		assertCode(deleteItem(newCoach, client, item), 404, "MEAL_ITEM_NOT_FOUND");
		assertCode(addItem(newCoach, client, meal, grams(a.getId(), "10")), 404, "MEAL_NOT_FOUND");
		assertCode(patchItem(coach, client, item, "{\"quantityG\":100}"), 404, "CLIENT_NOT_FOUND");
		assertThat(jdbc.queryForObject("SELECT quantity_g FROM meal_item WHERE id = ?", BigDecimal.class, item))
			.isEqualByComparingTo("150");
	}

	@Test
	void totalsAndUsageFollowEdits() throws Exception {
		Food a = food(coach, "A", "100.0");
		Food b = food(coach, "B", "250.0");
		Food mine = food(client, "Mine", "100.0");
		String plan = planToday(client, grams(a.getId(), "150"), grams(b.getId(), "100"));

		patchItem(client, client, itemId(plan, 0, 1), "{\"removed\":true}").andExpect(status().isOk());
		patchItem(client, client, itemId(plan, 0, 2), "{\"quantityG\":50}").andExpect(status().isOk());
		UUID added = itemAt(addItem(client, client, mealId(plan, 0), grams(mine.getId(), "100"))
			.andExpect(status().isCreated()), 2);

		// 125 (B, 50 g) + 100 (own food); the removed A is out.
		day(coach, TODAY).andExpect(jsonPath("$.totals.kcal").value(225.0))
			.andExpect(jsonPath("$.meals[0].totals.kcal").value(225.0));
		mockMvc
			.perform(auth(get("/api/v1/clients/" + client.getId() + "/meal-days?from=" + TODAY + "&to=" + TODAY),
					coach))
			.andExpect(status().isOk())
			.andExpect(jsonPath("$.days", hasSize(1)))
			.andExpect(jsonPath("$.days[0].totals.kcal").value(225.0));

		assertCode(mockMvc.perform(auth(delete("/api/v1/foods/" + mine.getId()), client)), 409, "FOOD_IN_USE");
		deleteItem(client, client, added).andExpect(status().isOk()).andExpect(jsonPath("$.totals.kcal").value(125.0));
		mockMvc.perform(auth(delete("/api/v1/foods/" + mine.getId()), client)).andExpect(status().isNoContent());
	}

}
