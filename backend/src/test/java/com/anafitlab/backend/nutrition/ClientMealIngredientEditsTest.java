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
import java.util.Map;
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
import com.anafitlab.backend.support.NotificationRows;
import com.anafitlab.backend.support.TestFixtures;

import tools.jackson.databind.ObjectMapper;

class ClientMealIngredientEditsTest extends IntegrationTestBase {

	/** The client (Europe/Bucharest) is on Wednesday 2026-11-18 at this instant. */
	private static final Instant NOW = Instant.parse("2026-11-18T09:00:00Z");

	private static final String TODAY = "2026-11-18";

	@Autowired
	MockMvc mockMvc;

	@Autowired
	NotificationRows notifications;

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

	@Test
	void clientChangesIngredient() throws Exception {
		Food a = food(coach, "A", "100.0", "40");
		Food b = food(coach, "B", "250.0");
		String plan = recipePlan(a, b);
		UUID item = itemId(plan, 0, 1);
		UUID ingA = ingredientId(item, 1);

		// A: 100 g -> 100 kcal; the item is 100 + 500 and the planned grams stay.
		patchIngredient(client, ingA, "{\"quantityG\":100}").andExpect(status().isOk())
			.andExpect(jsonPath("$.meals[0].items[0].ingredients[0].quantityG").value(100.0))
			.andExpect(jsonPath("$.meals[0].items[0].ingredients[0].originalQuantityG").value(80.0))
			.andExpect(jsonPath("$.meals[0].items[0].ingredients[0].nutrients.kcal").value(100.0))
			.andExpect(jsonPath("$.meals[0].items[0].nutrients.kcal").value(600.0))
			.andExpect(jsonPath("$.meals[0].items[0].originalServings").value(2.0))
			.andExpect(jsonPath("$.totals.kcal").value(600.0));
		assertThat(jdbc.queryForObject("SELECT modified_by FROM meal_item_ingredient WHERE id = ?", UUID.class, ingA))
			.isEqualTo(client.getId());
		assertThat(jdbc.queryForObject("SELECT modified_by FROM meal_item WHERE id = ?", UUID.class, item))
			.isEqualTo(client.getId());

		// Portions: 2 x 40 g = 80 g.
		patchIngredient(client, ingA, "{\"portionCount\":2}").andExpect(status().isOk())
			.andExpect(jsonPath("$.meals[0].items[0].ingredients[0].quantityG").value(80.0))
			.andExpect(jsonPath("$.meals[0].items[0].ingredients[0].portionCount").value(2.0))
			.andExpect(jsonPath("$.meals[0].items[0].nutrients.kcal").value(580.0));

		assertFieldCode(patchIngredient(client, ingA, "{}"), "quantityG", "ONE_FIELD");
		assertFieldCode(patchIngredient(client, ingA, "{\"quantityG\":100,\"removed\":true}"), "quantityG",
				"ONE_FIELD");
		assertFieldCode(patchIngredient(client, ingA, "{\"quantityG\":0}"), "quantityG", "OUT_OF_RANGE");
		assertFieldCode(patchIngredient(client, ingredientId(item, 2), "{\"portionCount\":1}"), "portionCount",
				"NO_PORTION");
		assertCode(patchIngredient(client, UUID.randomUUID(), "{\"quantityG\":10}"), 404, "MEAL_ITEM_NOT_FOUND");
	}

	@Test
	void coachChangesIngredient() throws Exception {
		Food a = food(coach, "A", "100.0");
		Food b = food(coach, "B", "250.0");
		Food mine = food(client, "Mine", "200.0");
		String plan = recipePlan(a, b);
		UUID item = itemId(plan, 0, 1);

		patchIngredient(coach, ingredientId(item, 1), "{\"quantityG\":60}").andExpect(status().isOk())
			.andExpect(jsonPath("$.meals[0].items[0].ingredients[0].quantityG").value(60.0))
			.andExpect(jsonPath("$.meals[0].items[0].ingredients[0].originalQuantityG").value(60.0))
			.andExpect(jsonPath("$.meals[0].items[0].nutrients.kcal").value(560.0));
		assertThat(jdbc.queryForObject("SELECT modified_by FROM meal_item_ingredient WHERE id = ?", UUID.class,
				ingredientId(item, 1)))
			.isEqualTo(coach.getId());

		// On a client-added ingredient only the current value moves.
		addIngredient(client, item, "{\"foodId\":\"" + mine.getId() + "\",\"quantityG\":50}")
			.andExpect(status().isCreated());
		patchIngredient(coach, ingredientId(item, 3), "{\"quantityG\":70}").andExpect(status().isOk())
			.andExpect(jsonPath("$.meals[0].items[0].ingredients[2].quantityG").value(70.0))
			.andExpect(jsonPath("$.meals[0].items[0].ingredients[2].addedByClient").value(true))
			.andExpect(jsonPath("$.meals[0].items[0].ingredients[2].originalQuantityG").value(nullValue()))
			.andExpect(jsonPath("$.meals[0].items[0].nutrients.kcal").value(700.0));

		assertFieldCode(patchIngredient(coach, ingredientId(item, 1), "{\"removed\":true}"), "removed",
				"NOT_ALLOWED");
	}

	@Test
	void removeRestoreDeleteIngredient() throws Exception {
		Food a = food(coach, "A", "100.0");
		Food b = food(coach, "B", "250.0");
		Food mine = food(client, "Mine", "200.0");
		String plan = recipePlan(a, b);
		UUID item = itemId(plan, 0, 1);
		UUID ingB = ingredientId(item, 2);

		patchIngredient(client, ingB, "{\"removed\":true}").andExpect(status().isOk())
			.andExpect(jsonPath("$.meals[0].items[0].ingredients[1].removed").value(true))
			.andExpect(jsonPath("$.meals[0].items[0].nutrients.kcal").value(80.0))
			.andExpect(jsonPath("$.totals.kcal").value(80.0));
		patchIngredient(client, ingB, "{\"removed\":false}").andExpect(status().isOk())
			.andExpect(jsonPath("$.meals[0].items[0].nutrients.kcal").value(580.0));

		// A planned ingredient cannot be deleted by the client; the coach can delete it.
		assertCode(deleteIngredient(client, ingB), 409, "MEAL_ITEM_PLANNED");

		addIngredient(client, item, "{\"foodId\":\"" + mine.getId() + "\",\"quantityG\":50}")
			.andExpect(status().isCreated());
		UUID added = ingredientId(item, 3);
		assertFieldCode(patchIngredient(client, added, "{\"removed\":true}"), "removed", "NOT_ALLOWED");
		deleteIngredient(client, added).andExpect(status().isOk())
			.andExpect(jsonPath("$.meals[0].items[0].ingredients", hasSize(2)))
			.andExpect(jsonPath("$.meals[0].items[0].nutrients.kcal").value(580.0));

		deleteIngredient(coach, ingB).andExpect(status().isOk())
			.andExpect(jsonPath("$.meals[0].items[0].ingredients", hasSize(1)))
			.andExpect(jsonPath("$.meals[0].items[0].nutrients.kcal").value(80.0));
		assertCode(deleteIngredient(coach, ingB), 404, "MEAL_ITEM_NOT_FOUND");
	}

	@Test
	void addIngredient() throws Exception {
		Food a = food(coach, "A", "100.0");
		Food b = food(coach, "B", "250.0");
		Food egg = food(coach, "Egg", "140.0", "50");
		Food mine = food(client, "Mine", "200.0");
		AppUser otherCoach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach2@x.test");
		Food foreign = food(otherCoach, "Foreign", "100.0");
		String plan = planToday(client, servings(recipe(coach, "PRIVATE", a, "80", b, "200"), "2"),
				grams(a.getId(), "100"));
		UUID item = itemId(plan, 0, 1);
		UUID foodItem = itemId(plan, 0, 2);

		// 2 portions x 50 g = 100 g at 140 kcal.
		addIngredient(client, item, "{\"foodId\":\"" + egg.getId() + "\",\"portionCount\":2}")
			.andExpect(status().isCreated())
			.andExpect(jsonPath("$.meals[0].items[0].ingredients", hasSize(3)))
			.andExpect(jsonPath("$.meals[0].items[0].ingredients[2].foodId").value(egg.getId().toString()))
			.andExpect(jsonPath("$.meals[0].items[0].ingredients[2].quantityG").value(100.0))
			.andExpect(jsonPath("$.meals[0].items[0].ingredients[2].portionCount").value(2.0))
			.andExpect(jsonPath("$.meals[0].items[0].ingredients[2].addedByClient").value(true))
			.andExpect(jsonPath("$.meals[0].items[0].ingredients[2].originalQuantityG").value(nullValue()))
			.andExpect(jsonPath("$.meals[0].items[0].nutrients.kcal").value(720.0));

		// The coach's add is planned.
		addIngredient(coach, item, "{\"foodId\":\"" + mine.getId() + "\",\"quantityG\":50}")
			.andExpect(status().isCreated());
		addIngredient(coach, item, "{\"foodId\":\"" + a.getId() + "\",\"quantityG\":10}")
			.andExpect(status().isCreated())
			.andExpect(jsonPath("$.meals[0].items[0].ingredients[4].addedByClient").value(false))
			.andExpect(jsonPath("$.meals[0].items[0].ingredients[4].originalQuantityG").value(10.0));

		assertFieldCode(addIngredient(client, item, "{\"foodId\":\"" + foreign.getId() + "\",\"quantityG\":10}"),
				"foodId", "FOOD_NOT_ALLOWED");
		assertFieldCode(addIngredient(client, item, "{\"foodId\":\"" + UUID.randomUUID() + "\",\"quantityG\":10}"),
				"foodId", "FOOD_NOT_ALLOWED");
		assertFieldCode(addIngredient(client, item, "{\"quantityG\":10}"), "foodId", "REQUIRED");
		assertFieldCode(addIngredient(client, item, "{\"foodId\":\"" + a.getId() + "\"}"), "quantityG", "REQUIRED");
		assertFieldCode(addIngredient(client, item,
				"{\"foodId\":\"" + a.getId() + "\",\"quantityG\":10,\"portionCount\":1}"), "portionCount",
				"ONE_AMOUNT");
		assertFieldCode(addIngredient(client, item, "{\"foodId\":\"" + a.getId() + "\",\"portionCount\":1}"),
				"portionCount", "NO_PORTION");

		// A FOOD item takes no ingredients.
		assertCode(addIngredient(client, foodItem, "{\"foodId\":\"" + a.getId() + "\",\"quantityG\":10}"), 404,
				"MEAL_ITEM_NOT_FOUND");
	}

	@Test
	void addIngredientLimit() throws Exception {
		Food a = food(coach, "A", "100.0");
		Food b = food(coach, "B", "250.0");
		String plan = recipePlan(a, b);
		UUID item = itemId(plan, 0, 1);
		String body = "{\"foodId\":\"" + a.getId() + "\",\"quantityG\":1}";
		for (int i = 0; i < 48; i++) {
			addIngredient(coach, item, body).andExpect(status().isCreated());
		}
		assertFieldCode(addIngredient(coach, item, body), "ingredients", "TOO_MANY");
	}

	@Test
	void ingredientEditLocked() throws Exception {
		Food a = food(coach, "A", "100.0");
		Food b = food(coach, "B", "250.0");
		String plan = recipePlan(a, b);
		UUID item = itemId(plan, 0, 1);
		UUID ing = ingredientId(item, 1);
		String add = "{\"foodId\":\"" + a.getId() + "\",\"quantityG\":10}";

		// Two days later: the client's window starts yesterday (the 19th), the coach's today.
		clock.set(Instant.parse("2026-11-20T09:00:00Z"));
		assertCode(patchIngredient(client, ing, "{\"quantityG\":10}"), 409, "DAY_LOCKED");
		assertCode(addIngredient(client, item, add), 409, "DAY_LOCKED");
		assertCode(deleteIngredient(client, ing), 409, "DAY_LOCKED");
		assertCode(patchIngredient(coach, ing, "{\"quantityG\":10}"), 409, "DAY_LOCKED");
		assertCode(addIngredient(coach, item, add), 409, "DAY_LOCKED");
		assertCode(deleteIngredient(coach, ing), 409, "DAY_LOCKED");
	}

	@Test
	void editsUseTheFoodEvenWhenItWasDeleted() throws Exception {
		Food a = food(coach, "A", "100.0");
		Food b = food(coach, "B", "250.0");
		String plan = planToday(client, grams(b.getId(), "100"), servings(recipe(coach, "PRIVATE", a, "80", b, "200"), "2"));
		UUID foodItem = itemId(plan, 0, 1);
		UUID recipeItem = itemId(plan, 0, 2);
		jdbc.update("UPDATE food SET deleted_at = now() WHERE id IN (?, ?)", a.getId(), b.getId());

		patchItem(client, client, foodItem, "{\"quantityG\":200}").andExpect(status().isOk())
			.andExpect(jsonPath("$.meals[0].items[0].nutrients.kcal").value(500.0));
		// B at 100 g = 250 kcal, A stays 80.
		patchIngredient(client, ingredientId(recipeItem, 2), "{\"quantityG\":100}").andExpect(status().isOk())
			.andExpect(jsonPath("$.meals[0].items[1].ingredients[1].nutrients.kcal").value(250.0))
			.andExpect(jsonPath("$.meals[0].items[1].nutrients.kcal").value(330.0));
	}

	@Test
	void planIdOfIngredientFindsTheClientsIngredient() throws Exception {
		Food a = food(coach, "A", "100.0");
		Food b = food(coach, "B", "250.0");
		String plan = recipePlan(a, b);
		UUID ing = ingredientId(itemId(plan, 0, 1), 1);

		assertThat(dayRepository.planIdOfIngredient(ing, client.getId())).contains(UUID.fromString(plan));
		assertThat(dayRepository.planIdOfIngredient(ing, UUID.randomUUID())).isEmpty();
	}

	// ---- notifications

	/** A two-day plan from today, each day holding the same recipe item. */
	private String twoDayRecipePlan(Food a, Food b) throws Exception {
		String t = template(coach, 1);
		saveDay(coach, t, 0, servings(recipe(coach, "PRIVATE", a, "80", b, "200"), "2"));
		return assigned(coach, t, client, TODAY, 2);
	}

	private Map<String, Object> notificationRow() {
		return jdbc.queryForMap("SELECT id, read_at FROM notification WHERE user_id = ?", coach.getId());
	}

	@Test
	void clientEditsNotifyCoachOncePerDay() throws Exception {
		Food a = food(coach, "A", "100.0");
		Food b = food(coach, "B", "250.0");
		Food mine = food(client, "Mine", "200.0");
		UUID item = itemId(recipePlan(a, b), 0, 1);

		patchIngredient(client, ingredientId(item, 1), "{\"quantityG\":100}").andExpect(status().isOk());
		addIngredient(client, item, "{\"foodId\":\"" + mine.getId() + "\",\"quantityG\":50}")
			.andExpect(status().isCreated());
		deleteIngredient(client, ingredientId(item, 3)).andExpect(status().isOk());

		assertThat(notifications.forUser(coach.getId())).singleElement().satisfies(row -> {
			assertThat(row.get("type")).isEqualTo("RECIPE_CUSTOMIZED");
			assertThat(row.get("related_user_id")).isEqualTo(client.getId());
			assertThat(row.get("payload")).isEqualTo(Map.of("date", TODAY));
			assertThat(row.get("read_at")).isNull();
		});
	}

	/** Each of the three ingredient edits notifies on its own. */
	@Test
	void addAloneAndDeleteAloneNotify() throws Exception {
		Food a = food(coach, "A", "100.0");
		Food b = food(coach, "B", "250.0");
		UUID item = itemId(recipePlan(a, b), 0, 1);

		addIngredient(client, item, "{\"foodId\":\"" + a.getId() + "\",\"quantityG\":50}")
			.andExpect(status().isCreated());
		assertThat(notifications.forUser(coach.getId())).hasSize(1);

		jdbc.update("DELETE FROM notification");
		deleteIngredient(client, ingredientId(item, 3)).andExpect(status().isOk());
		assertThat(notifications.forUser(coach.getId())).hasSize(1);
	}

	@Test
	void editAfterReadResurfaces() throws Exception {
		Food a = food(coach, "A", "100.0");
		Food b = food(coach, "B", "250.0");
		UUID ing = ingredientId(itemId(recipePlan(a, b), 0, 1), 1);
		patchIngredient(client, ing, "{\"quantityG\":100}").andExpect(status().isOk());
		Object id = notificationRow().get("id");
		mockMvc.perform(auth(post("/api/v1/notifications/" + id + "/read"), coach)).andExpect(status().isNoContent());
		assertThat(notificationRow().get("read_at")).isNotNull();

		patchIngredient(client, ing, "{\"quantityG\":120}").andExpect(status().isOk());

		assertThat(notificationRow().get("id")).isEqualTo(id);
		assertThat(notificationRow().get("read_at")).isNull();
	}

	@Test
	void otherDayIsAnotherNotification() throws Exception {
		Food a = food(coach, "A", "100.0");
		Food b = food(coach, "B", "250.0");
		String plan = twoDayRecipePlan(a, b);

		patchIngredient(client, ingredientId(itemId(plan, 0, 1), 1), "{\"quantityG\":100}")
			.andExpect(status().isOk());
		patchIngredient(client, ingredientId(itemId(plan, 1, 1), 1), "{\"quantityG\":100}")
			.andExpect(status().isOk());

		assertThat(notifications.forUser(coach.getId())).extracting(row -> row.get("payload"))
			.containsExactlyInAnyOrder(Map.of("date", TODAY), Map.of("date", "2026-11-19"));
	}

	@Test
	void coachEditsWriteNothing() throws Exception {
		Food a = food(coach, "A", "100.0");
		Food b = food(coach, "B", "250.0");
		UUID item = itemId(recipePlan(a, b), 0, 1);

		patchIngredient(coach, ingredientId(item, 1), "{\"quantityG\":60}").andExpect(status().isOk());
		addIngredient(coach, item, "{\"foodId\":\"" + a.getId() + "\",\"quantityG\":10}")
			.andExpect(status().isCreated());
		deleteIngredient(coach, ingredientId(item, 3)).andExpect(status().isOk());

		assertThat(notifications.forUser(coach.getId())).isEmpty();
		// Only the assignment from the setup.
		assertThat(notifications.forUser(client.getId())).extracting(row -> row.get("type"))
			.containsExactly("MEAL_PLAN_ASSIGNED");
	}

	@Test
	void rejectedEditWritesNothing() throws Exception {
		Food a = food(coach, "A", "100.0");
		Food b = food(coach, "B", "250.0");
		UUID item = itemId(recipePlan(a, b), 0, 1);

		assertCode(deleteIngredient(client, ingredientId(item, 2)), 409, "MEAL_ITEM_PLANNED");

		assertThat(notifications.forUser(coach.getId())).isEmpty();
	}

}
