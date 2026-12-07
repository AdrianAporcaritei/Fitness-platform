package com.anafitlab.backend.nutrition;

import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.math.BigDecimal;
import java.time.Instant;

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

class ClientMealDaysTest extends IntegrationTestBase {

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
	com.anafitlab.backend.nutrition.repository.MealPlanDayRepository dayRepository;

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
		Food f = new Food();
		f.setOwnerId(owner.getId());
		f.setSource(FoodSource.COACH);
		f.setName(name);
		f.setKcal100g(new BigDecimal(kcal));
		f.setProtein100g(new BigDecimal("10.0"));
		f.setCarbs100g(new BigDecimal("20.0"));
		f.setFat100g(new BigDecimal("5.0"));
		return foods.saveAndFlush(f);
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

	private void saveDay(AppUser owner, String templateId, int dayIndex, String notes, String... items)
			throws Exception {
		String body = "{\"notes\":" + (notes == null ? "null" : "\"" + notes + "\"")
				+ ",\"meals\":[{\"mealType\":\"LUNCH\",\"items\":[" + String.join(",", items) + "]}]}";
		mockMvc
			.perform(auth(put("/api/v1/meal-plans/" + templateId + "/days/" + dayIndex), owner)
				.contentType(MediaType.APPLICATION_JSON)
				.content(body))
			.andExpect(status().isOk());
	}

	private static String grams(Object foodId, String g) {
		return "{\"kind\":\"FOOD\",\"foodId\":\"" + foodId + "\",\"quantityG\":" + g + "}";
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

	private ResultActions range(AppUser actor, AppUser forClient, String query) throws Exception {
		return mockMvc.perform(auth(get("/api/v1/clients/" + forClient.getId() + "/meal-days" + query), actor));
	}

	private ResultActions day(AppUser actor, AppUser forClient, String date) throws Exception {
		return mockMvc.perform(auth(get("/api/v1/clients/" + forClient.getId() + "/meal-days/" + date), actor));
	}

	private static void assertCode(ResultActions result, int status, String code) throws Exception {
		result.andExpect(status().is(status)).andExpect(jsonPath("$.code").value(code));
	}

	private static void assertFieldCode(ResultActions result, String field, String code) throws Exception {
		result.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("VALIDATION_FAILED"))
			.andExpect(jsonPath("$.errors[?(@.field=='" + field + "')].code").value(hasItem(code)));
	}

	private void target(String from, String to, int kcal) {
		jdbc.update("""
				INSERT INTO nutrition_target (client_id, valid_from, valid_to, kcal, protein_g, carbs_g, fat_g, origin)
				VALUES (?, ?::date, ?::date, ?, 150.0, 200.5, 60.0, 'CALCULATED')""", client.getId(), from, to, kcal);
	}

	private void targetPlan() throws Exception {
		String t = template(coach, 1);
		saveDay(coach, t, 0, null);
		assigned(coach, t, client, "2026-11-18", 10);
		clock.set(Instant.parse("2026-11-18T09:00:00Z"));
		target("2026-11-20", "2026-11-24", 2000);
		target("2026-11-25", null, 2200);
	}

	@Test
	void dayCarriesTargetValidOnDate() throws Exception {
		targetPlan();
		day(coach, client, "2026-11-19").andExpect(status().isOk()).andExpect(jsonPath("$.target").value(nullValue()));
		day(coach, client, "2026-11-20").andExpect(jsonPath("$.target.kcal").value(2000))
			.andExpect(jsonPath("$.target.proteinG").value(150.0))
			.andExpect(jsonPath("$.target.carbsG").value(200.5))
			.andExpect(jsonPath("$.target.fatG").value(60.0));
		day(coach, client, "2026-11-24").andExpect(jsonPath("$.target.kcal").value(2000));
		day(coach, client, "2026-11-25").andExpect(jsonPath("$.target.kcal").value(2200));
	}

	@Test
	void clientSeesTargetOnDay() throws Exception {
		targetPlan();
		day(client, client, "2026-11-19").andExpect(jsonPath("$.target").value(nullValue()));
		day(client, client, "2026-11-22").andExpect(jsonPath("$.target.kcal").value(2000));
		day(client, client, "2026-11-26").andExpect(jsonPath("$.target.kcal").value(2200));
	}

	// ---- range

	@Test
	void defaultRangeIsClientWeek() throws Exception {
		range(client, client, "").andExpect(status().isOk())
			.andExpect(jsonPath("$.today").value("2026-11-18"))
			.andExpect(jsonPath("$.from").value("2026-11-16"))
			.andExpect(jsonPath("$.to").value("2026-11-22"))
			.andExpect(jsonPath("$.days", hasSize(0)));
	}

	@Test
	void rangeListsOnlyPlannedDates() throws Exception {
		Food a = food(coach, "A", "100.0");
		String t = template(coach, 3);
		saveDay(coach, t, 0, null, grams(a.getId(), "150"));
		saveDay(coach, t, 1, null);
		saveDay(coach, t, 2, null, grams(a.getId(), "200"), grams(a.getId(), "50"));
		String plan = assigned(coach, t, client, "2026-11-18", 3);
		// A removed item does not count.
		jdbc.update("""
				UPDATE meal_item SET is_removed = true WHERE position = 2 AND meal_id IN (SELECT m.id FROM meal m
				JOIN meal_plan_day d ON d.id = m.meal_plan_day_id WHERE d.meal_plan_id = ?::uuid)""", plan);

		range(coach, client, "?from=2026-11-16&to=2026-11-22").andExpect(status().isOk())
			.andExpect(jsonPath("$.days", hasSize(3)))
			.andExpect(jsonPath("$.days[*].date").value(contains("2026-11-18", "2026-11-19", "2026-11-20")))
			.andExpect(jsonPath("$.days[*].planId").value(contains(plan, plan, plan)))
			.andExpect(jsonPath("$.days[0].totals.kcal").value(150.0))
			.andExpect(jsonPath("$.days[0].totals.proteinG").value(15.0))
			.andExpect(jsonPath("$.days[1].totals.kcal").value(0.0))
			.andExpect(jsonPath("$.days[1].totals.fibreG").value(0.0))
			.andExpect(jsonPath("$.days[2].totals.kcal").value(200.0));
		day(coach, client, "2026-11-18").andExpect(jsonPath("$.totals.kcal").value(150.0));
		day(coach, client, "2026-11-19").andExpect(jsonPath("$.totals.kcal").value(0.0));
		day(coach, client, "2026-11-20").andExpect(jsonPath("$.totals.kcal").value(200.0));
	}

	@Test
	void rangeSpansTwoPlans() throws Exception {
		String t = template(coach, 1);
		// Dates before today cannot be assigned, so move the clock back for the earlier plans.
		clock.set(Instant.parse("2026-11-10T09:00:00Z"));
		String early = assigned(coach, t, client, "2026-11-10", 5);
		String late = assigned(coach, t, client, "2026-11-15", 6);
		clock.set(NOW);

		range(coach, client, "?from=2026-11-12&to=2026-11-16").andExpect(status().isOk())
			.andExpect(jsonPath("$.days", hasSize(5)))
			.andExpect(jsonPath("$.days[*].date")
				.value(contains("2026-11-12", "2026-11-13", "2026-11-14", "2026-11-15", "2026-11-16")))
			.andExpect(jsonPath("$.days[*].planId").value(contains(early, early, early, late, late)));
	}

	@Test
	void rangeValidation() throws Exception {
		assertFieldCode(range(client, client, "?from=2026-11-16"), "to", "REQUIRED");
		assertFieldCode(range(client, client, "?to=2026-11-16"), "from", "REQUIRED");
		assertFieldCode(range(client, client, "?from=2026-11-16&to=2026-11-15"), "to", "OUT_OF_RANGE");
		assertFieldCode(range(client, client, "?from=2026-11-01&to=2026-01-02"), "to", "OUT_OF_RANGE");
		// 2026-01-01 ... 2026-03-04 is 63 days, ... 03-03 is 62.
		assertFieldCode(range(client, client, "?from=2026-01-01&to=2026-03-04"), "to", "OUT_OF_RANGE");
		range(client, client, "?from=2026-01-01&to=2026-03-03").andExpect(status().isOk())
			.andExpect(jsonPath("$.to").value("2026-03-03"));
		assertCode(range(client, client, "?from=nope&to=2026-03-03"), 400, "MALFORMED_REQUEST");
	}

	// ---- day

	@Test
	void mealCarriesEatenAt() throws Exception {
		Food a = food(coach, "A", "100.0");
		String t = template(coach, 1);
		saveDay(coach, t, 0, null, grams(a.getId(), "150"));
		String plan = assigned(coach, t, client, "2026-11-18", 2);
		// Template meals never carry a time.
		mockMvc
			.perform(auth(put("/api/v1/meal-plans/" + t + "/days/0"), coach).contentType(MediaType.APPLICATION_JSON)
				.content("{\"notes\":null,\"meals\":[{\"mealType\":\"LUNCH\",\"items\":[" + grams(a.getId(), "150")
						+ "]}]}"))
			.andExpect(status().isOk())
			.andExpect(jsonPath("$.days[0].meals[0].eatenAt").value(nullValue()));
		day(client, client, "2026-11-18").andExpect(jsonPath("$.meals[0].eatenAt").value(nullValue()));

		jdbc.update("""
				UPDATE meal SET eaten_at = '2026-11-18T08:30:00Z' WHERE meal_plan_day_id IN (
				SELECT id FROM meal_plan_day WHERE meal_plan_id = ?::uuid AND day_index = 0)""", plan);

		day(client, client, "2026-11-18").andExpect(jsonPath("$.meals[0].eatenAt").value("2026-11-18T08:30:00Z"));
		day(client, client, "2026-11-19").andExpect(jsonPath("$.meals[0].eatenAt").value(nullValue()));
	}

	@Test
	void dayDetail() throws Exception {
		Food a = food(coach, "A", "100.0");
		Food b = food(coach, "B", "250.0");
		String recipe = mockMvc
			.perform(auth(post("/api/v1/recipes"), coach).contentType(MediaType.APPLICATION_JSON)
				.content("{\"title\":\"Porridge\",\"servings\":2,\"visibility\":\"PRIVATE\",\"ingredients\":["
						+ "{\"foodId\":\"" + a.getId() + "\",\"quantityG\":80},{\"foodId\":\"" + b.getId()
						+ "\",\"quantityG\":200}]}"))
			.andExpect(status().isCreated())
			.andReturn()
			.getResponse()
			.getContentAsString();
		String recipeId = json.readTree(recipe).get("id").asString();
		// Library food, named differently in Romanian.
		var library = jdbc.queryForMap("""
				SELECT f.id, t.name FROM food f JOIN food_translation t ON t.food_id = f.id AND t.locale = 'ro'
				WHERE f.source = 'SYSTEM' AND t.name <> f.name LIMIT 1""");
		String t = template(coach, 2);
		saveDay(coach, t, 0, "Eat well", grams(a.getId(), "150"), grams(library.get("id"), "100"),
				"{\"kind\":\"RECIPE\",\"recipeId\":\"" + recipeId + "\",\"servings\":1}");
		String plan = assigned(coach, t, client, "2026-11-18", 4);

		// Day 2 repeats template day 0.
		day(client, client, "2026-11-20").andExpect(status().isOk())
			.andExpect(jsonPath("$.date").value("2026-11-20"))
			.andExpect(jsonPath("$.today").value("2026-11-18"))
			.andExpect(jsonPath("$.planId").value(plan))
			.andExpect(jsonPath("$.planName").value("Cut"))
			.andExpect(jsonPath("$.planStatus").value("ACTIVE"))
			.andExpect(jsonPath("$.dayIndex").value(2))
			.andExpect(jsonPath("$.notes").value("Eat well"))
			.andExpect(jsonPath("$.meals", hasSize(1)))
			.andExpect(jsonPath("$.meals[0].mealType").value("LUNCH"))
			.andExpect(jsonPath("$.meals[0].items", hasSize(3)))
			.andExpect(jsonPath("$.meals[0].items[0].foodName").value("A"))
			.andExpect(jsonPath("$.meals[0].items[2].kind").value("RECIPE"))
			.andExpect(jsonPath("$.meals[0].items[2].ingredients", hasSize(2)));
		// Meal totals and day totals agree: 150 g A = 150, 100 g library, 1 serving = 40 + 250 = 290.
		var body = json.readTree(day(client, client, "2026-11-20").andReturn().getResponse().getContentAsString());
		BigDecimal meal = body.get("meals").get(0).get("totals").get("kcal").decimalValue();
		BigDecimal total = body.get("totals").get("kcal").decimalValue();
		org.assertj.core.api.Assertions.assertThat(total).isEqualByComparingTo(meal);
		org.assertj.core.api.Assertions.assertThat(total).isGreaterThan(new BigDecimal("440"));

		mockMvc
			.perform(auth(get("/api/v1/clients/" + client.getId() + "/meal-days/2026-11-20"), client)
				.header(HttpHeaders.ACCEPT_LANGUAGE, "ro"))
			.andExpect(status().isOk())
			.andExpect(jsonPath("$.meals[0].items[1].foodName").value(library.get("name")));
	}

	@Test
	void dayWithoutPlan404() throws Exception {
		assertCode(day(client, client, "2026-11-18"), 404, "MEAL_DAY_NOT_FOUND");
		String t = template(coach, 1);
		String plan = assigned(coach, t, client, "2026-11-18", 5);
		day(client, client, "2026-11-22").andExpect(status().isOk());
		jdbc.update("UPDATE meal_plan SET status = 'ENDED', ended_at = now(), length_days = 2 WHERE id = ?::uuid",
				plan);
		jdbc.update("DELETE FROM meal_plan_day WHERE meal_plan_id = ?::uuid AND day_index > 1", plan);
		day(client, client, "2026-11-19").andExpect(status().isOk()).andExpect(jsonPath("$.planStatus").value("ENDED"));
		assertCode(day(client, client, "2026-11-20"), 404, "MEAL_DAY_NOT_FOUND");
		assertCode(day(client, client, "2026-11-17"), 404, "MEAL_DAY_NOT_FOUND");
		range(client, client, "?from=2026-11-16&to=2026-11-22").andExpect(jsonPath("$.days", hasSize(2)));
	}

	@Test
	void previousCoachPlansHiddenFromNewCoach() throws Exception {
		String t = template(coach, 1);
		String plan = assigned(coach, t, client, "2026-11-18", 3);
		jdbc.update("UPDATE coach_client SET status = 'ENDED', ended_at = now() WHERE client_id = ?", client.getId());
		AppUser other = fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach2@x.test");
		fixtures.link(other, client, RelationshipStatus.ACTIVE);

		range(other, client, "?from=2026-11-16&to=2026-11-22").andExpect(status().isOk())
			.andExpect(jsonPath("$.days", hasSize(0)));
		assertCode(day(other, client, "2026-11-18"), 404, "MEAL_DAY_NOT_FOUND");
		range(client, client, "?from=2026-11-16&to=2026-11-22").andExpect(status().isOk())
			.andExpect(jsonPath("$.days", hasSize(3)))
			.andExpect(jsonPath("$.days[0].planId").value(plan));
		day(client, client, "2026-11-18").andExpect(status().isOk());
	}

	@Test
	void accessRules() throws Exception {
		String t = template(coach, 1);
		assigned(coach, t, client, "2026-11-18", 1);
		day(client, client, "2026-11-18").andExpect(status().isOk()).andExpect(jsonPath("$.notes").value(nullValue()));

		jdbc.update("UPDATE coach_client SET status = 'PAUSED' WHERE client_id = ?", client.getId());
		day(coach, client, "2026-11-18").andExpect(status().isOk());
		range(coach, client, "").andExpect(status().isOk());

		AppUser stranger = fixtures.user(Role.COACH, UserStatus.ACTIVE, "stranger@x.test");
		assertCode(day(stranger, client, "2026-11-18"), 404, "CLIENT_NOT_FOUND");
		assertCode(range(stranger, client, ""), 404, "CLIENT_NOT_FOUND");
		AppUser otherClient = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "other@x.test");
		assertCode(day(otherClient, client, "2026-11-18"), 404, "CLIENT_NOT_FOUND");
		assertCode(range(otherClient, client, ""), 404, "CLIENT_NOT_FOUND");

		jdbc.update("UPDATE coach_client SET status = 'ENDED', ended_at = now() WHERE client_id = ?",
				client.getId());
		assertCode(day(coach, client, "2026-11-18"), 404, "CLIENT_NOT_FOUND");
		assertCode(range(coach, client, ""), 404, "CLIENT_NOT_FOUND");
	}

	// ---- markers, editable, food owners

	private String longPlan(AppUser forClient, Food... items) throws Exception {
		String t = template(coach, 1);
		saveDay(coach, t, 0, null, java.util.Arrays.stream(items).map(f -> grams(f.getId(), "150")).toArray(String[]::new));
		clock.set(Instant.parse("2026-11-10T09:00:00Z"));
		String plan = assigned(coach, t, forClient, "2026-11-10", 12);
		clock.set(NOW);
		return plan;
	}

	private ResultActions assertEditable(AppUser actor, String date, boolean expected) throws Exception {
		return day(actor, client, date).andExpect(status().isOk()).andExpect(jsonPath("$.editable").value(expected));
	}

	@Test
	void dayShowsMarkers() throws Exception {
		Food a = food(coach, "A", "100.0");
		String t = template(coach, 1);
		saveDay(coach, t, 0, null, grams(a.getId(), "150"), grams(a.getId(), "200"));
		String plan = assigned(coach, t, client, "2026-11-18", 1);
		jdbc.update("""
				UPDATE meal_item SET quantity_g = 120 WHERE position = 1 AND meal_id IN (SELECT m.id FROM meal m
				JOIN meal_plan_day d ON d.id = m.meal_plan_day_id WHERE d.meal_plan_id = ?::uuid)""", plan);
		jdbc.update("""
				UPDATE meal_item SET is_removed = true WHERE position = 2 AND meal_id IN (SELECT m.id FROM meal m
				JOIN meal_plan_day d ON d.id = m.meal_plan_day_id WHERE d.meal_plan_id = ?::uuid)""", plan);
		jdbc.update("""
				INSERT INTO meal_item (id, meal_id, kind, position, food_id, quantity_g, kcal, protein_g, carbs_g, fat_g,
				fibre_g, added_by_client, is_removed)
				SELECT gen_random_uuid(), meal_id, 'FOOD', 3, food_id, 50, 50, 5, 10, 2.5, 0, true, false
				FROM meal_item WHERE position = 1 AND meal_id IN (SELECT m.id FROM meal m
				JOIN meal_plan_day d ON d.id = m.meal_plan_day_id WHERE d.meal_plan_id = ?::uuid)""", plan);

		day(client, client, "2026-11-18").andExpect(status().isOk())
			.andExpect(jsonPath("$.meals[0].items", hasSize(3)))
			.andExpect(jsonPath("$.meals[0].items[0].quantityG").value(120.0))
			.andExpect(jsonPath("$.meals[0].items[0].originalQuantityG").value(150.0))
			.andExpect(jsonPath("$.meals[0].items[0].addedByClient").value(false))
			.andExpect(jsonPath("$.meals[0].items[0].removed").value(false))
			.andExpect(jsonPath("$.meals[0].items[1].removed").value(true))
			.andExpect(jsonPath("$.meals[0].items[2].addedByClient").value(true))
			.andExpect(jsonPath("$.meals[0].items[2].originalQuantityG").value(nullValue()))
			.andExpect(jsonPath("$.totals.kcal").value(200.0))
			.andExpect(jsonPath("$.meals[0].totals.kcal").value(200.0));
	}

	@Test
	void editableMatrix() throws Exception {
		Food a = food(coach, "A", "100.0");
		longPlan(client, a);
		assertEditable(client, "2026-11-17", true);
		assertEditable(client, "2026-11-16", false);
		assertEditable(client, "2026-11-18", true);
		assertEditable(client, "2026-11-21", true);
		assertEditable(coach, "2026-11-18", true);
		assertEditable(coach, "2026-11-17", false);

		jdbc.update("UPDATE coach_client SET status = 'PAUSED' WHERE client_id = ?", client.getId());
		assertEditable(client, "2026-11-18", false);
		assertEditable(coach, "2026-11-18", false);

		jdbc.update("UPDATE coach_client SET status = 'ENDED', ended_at = now() WHERE client_id = ?", client.getId());
		AppUser other = fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach2@x.test");
		fixtures.link(other, client, RelationshipStatus.ACTIVE);
		assertEditable(client, "2026-11-18", false);
	}

	@Test
	void editWindowsUseClientTimezone() throws Exception {
		Food a = food(coach, "A", "100.0");
		jdbc.update("UPDATE app_user SET timezone = 'Pacific/Auckland' WHERE id = ?", client.getId());
		longPlan(client, a);
		clock.set(Instant.parse("2026-11-17T12:00:00Z"));
		day(client, client, "2026-11-18").andExpect(jsonPath("$.today").value("2026-11-18"));
		assertEditable(client, "2026-11-17", true);
		assertEditable(client, "2026-11-16", false);
		assertEditable(coach, "2026-11-18", true);
		assertEditable(coach, "2026-11-17", false);
	}

	@Test
	void foodOwnerCLIENT() throws Exception {
		Food mine = food(client, "Mine", "100.0");
		Food theirs = food(coach, "Theirs", "100.0");
		String plan = longPlan(client, theirs);
		jdbc.update("""
				INSERT INTO meal_item (id, meal_id, kind, position, food_id, quantity_g, kcal, protein_g, carbs_g, fat_g,
				fibre_g, added_by_client, is_removed)
				SELECT gen_random_uuid(), m.id, 'FOOD', 2, ?, 50, 50, 5, 10, 2.5, 0, true, false FROM meal m
				JOIN meal_plan_day d ON d.id = m.meal_plan_day_id WHERE d.meal_plan_id = ?::uuid""",
				mine.getId(), plan);

		day(coach, client, "2026-11-18").andExpect(jsonPath("$.meals[0].items[0].foodOwner").value("OWN"))
			.andExpect(jsonPath("$.meals[0].items[1].foodOwner").value("CLIENT"));
		day(client, client, "2026-11-18").andExpect(jsonPath("$.meals[0].items[0].foodOwner").value("COACH"))
			.andExpect(jsonPath("$.meals[0].items[1].foodOwner").value("OWN"));
	}

	@Test
	void planIdLookupsAreScopedToTheClient() throws Exception {
		Food a = food(coach, "A", "100.0");
		String plan = longPlan(client, a);
		java.util.UUID meal = jdbc.queryForObject("""
				SELECT m.id FROM meal m JOIN meal_plan_day d ON d.id = m.meal_plan_day_id
				WHERE d.meal_plan_id = ?::uuid AND d.day_index = 0""", java.util.UUID.class, plan);
		java.util.UUID item = jdbc.queryForObject("SELECT id FROM meal_item WHERE meal_id = ?", java.util.UUID.class,
				meal);
		org.assertj.core.api.Assertions.assertThat(dayRepository.planIdOfMeal(meal, client.getId()))
			.contains(java.util.UUID.fromString(plan));
		org.assertj.core.api.Assertions.assertThat(dayRepository.planIdOfItem(item, client.getId()))
			.contains(java.util.UUID.fromString(plan));
		org.assertj.core.api.Assertions.assertThat(dayRepository.planIdOfItem(item, coach.getId())).isEmpty();
		org.assertj.core.api.Assertions.assertThat(dayRepository.planIdOfIngredient(item, client.getId())).isEmpty();
	}

}
