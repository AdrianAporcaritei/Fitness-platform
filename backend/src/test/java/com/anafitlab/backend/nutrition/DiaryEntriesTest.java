package com.anafitlab.backend.nutrition;

import static org.assertj.core.api.Assertions.assertThat;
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
import java.util.List;
import java.util.UUID;

import javax.sql.DataSource;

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
import com.anafitlab.backend.support.RowLockRace;
import com.anafitlab.backend.support.TestFixtures;

import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;

/** The diary write endpoints: extras and the day's notes. */
class DiaryEntriesTest extends IntegrationTestBase {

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
	DataSource dataSource;

	@Autowired
	com.anafitlab.backend.nutrition.service.DiaryEntryService service;

	@Autowired
	ObjectMapper json;

	@Autowired
	MutableClock clock;

	private final java.util.Set<String> loggedIds = new java.util.HashSet<>();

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

	private Food food(AppUser owner, String name, String kcal, String portionG) {
		Food f = new Food();
		if (owner != null) {
			f.setOwnerId(owner.getId());
		}
		f.setSource(owner == null ? FoodSource.SYSTEM
				: owner.getRole() == Role.CLIENT ? FoodSource.CLIENT : FoodSource.COACH);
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

	private Food food(AppUser owner, String name, String kcal) {
		return food(owner, name, kcal, null);
	}

	/** A recipe of the owner: 2 servings of two foods (per serving 100 kcal when both are 100 kcal/100 g, 100 g). */
	private String recipe(AppUser owner, String visibility, Food a) throws Exception {
		String response = mockMvc
			.perform(auth(post("/api/v1/recipes"), owner).contentType(MediaType.APPLICATION_JSON)
				.content("{\"title\":\"Porridge\",\"servings\":2,\"visibility\":\"" + visibility
						+ "\",\"ingredients\":[{\"foodId\":\"" + a.getId() + "\",\"quantityG\":200}]}"))
			.andExpect(status().isCreated())
			.andReturn()
			.getResponse()
			.getContentAsString();
		return json.readTree(response).get("id").asString();
	}

	private String url(String date, String suffix) {
		return "/api/v1/clients/" + client.getId() + "/diary/" + date + suffix;
	}

	private ResultActions add(AppUser actor, String date, String body) throws Exception {
		return mockMvc.perform(auth(post(url(date, "/entries")), actor).contentType(MediaType.APPLICATION_JSON)
			.content(body));
	}

	private ResultActions add(String body) throws Exception {
		return add(client, TODAY, body);
	}

	private ResultActions patchEntry(AppUser actor, String date, Object id, String body) throws Exception {
		return mockMvc.perform(auth(patch(url(date, "/entries/" + id)), actor).contentType(MediaType.APPLICATION_JSON)
			.content(body));
	}

	private ResultActions deleteEntry(AppUser actor, String date, Object id) throws Exception {
		return mockMvc.perform(auth(delete(url(date, "/entries/" + id)), actor));
	}

	private ResultActions notes(AppUser actor, String date, String body) throws Exception {
		return mockMvc.perform(auth(put(url(date, "/notes")), actor).contentType(MediaType.APPLICATION_JSON)
			.content(body));
	}

	private ResultActions day(String date) throws Exception {
		return mockMvc.perform(auth(get(url(date, "")), client));
	}

	private static String foodBody(String meal, Object foodId, String amount) {
		return "{\"mealType\":\"" + meal + "\",\"foodId\":\"" + foodId + "\"," + amount + "}";
	}

	private String addFood(String meal, Food f, String grams) throws Exception {
		String response = add(foodBody(meal, f.getId(), "\"quantityG\":" + grams)).andExpect(status().isCreated())
			.andReturn()
			.getResponse()
			.getContentAsString();
		// The reply is ordered by meal type, so the new entry is the one not seen before.
		for (JsonNode extra : json.readTree(response).get("extras")) {
			if (loggedIds.add(extra.get("id").asString())) {
				return extra.get("id").asString();
			}
		}
		throw new IllegalStateException("no new entry in " + response);
	}

	private static void assertField(ResultActions result, String field, String code) throws Exception {
		result.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("VALIDATION_FAILED"))
			.andExpect(jsonPath("$.errors[?(@.field=='" + field + "')].code").value(code));
	}

	private static void assertCode(ResultActions result, int status, String code) throws Exception {
		result.andExpect(status().is(status)).andExpect(jsonPath("$.code").value(code));
	}

	// ---- add

	@Test
	void addFoodByGrams() throws Exception {
		Food apple = food(coach, "Apple", "52.3");
		add(foodBody("SNACK", apple.getId(), "\"quantityG\":150")).andExpect(status().isCreated())
			.andExpect(jsonPath("$.extras", hasSize(1)))
			.andExpect(jsonPath("$.extras[0].name").value("Apple"))
			.andExpect(jsonPath("$.extras[0].kind").value("FOOD"))
			.andExpect(jsonPath("$.extras[0].quantityG").value(150.0))
			.andExpect(jsonPath("$.extras[0].portionCount").value(nullValue()))
			.andExpect(jsonPath("$.extras[0].nutrients.kcal").value(78.5))
			.andExpect(jsonPath("$.extras[0].editable").value(true))
			.andExpect(jsonPath("$.totals.eaten.kcal").value(78.5));
	}

	@Test
	void addFoodNameInClientsLanguage() throws Exception {
		Food f = food(null, "Rice", "130.0");
		jdbc.update("INSERT INTO food_translation (food_id, locale, name) VALUES (?, 'ro', 'Orez')", f.getId());
		mockMvc
			.perform(auth(post(url(TODAY, "/entries")), client).header(HttpHeaders.ACCEPT_LANGUAGE, "ro")
				.contentType(MediaType.APPLICATION_JSON)
				.content(foodBody("LUNCH", f.getId(), "\"quantityG\":100")))
			.andExpect(status().isCreated())
			.andExpect(jsonPath("$.extras[0].name").value("Orez"));
	}

	@Test
	void addFoodByPortions() throws Exception {
		Food f = food(coach, "Egg", "100.0", "30.0");
		add(foodBody("BREAKFAST", f.getId(), "\"portionCount\":2")).andExpect(status().isCreated())
			.andExpect(jsonPath("$.extras[0].quantityG").value(60.0))
			.andExpect(jsonPath("$.extras[0].portionCount").value(2.0))
			.andExpect(jsonPath("$.extras[0].nutrients.kcal").value(60.0));
	}

	@Test
	void addRecipeByServings() throws Exception {
		Food f = food(coach, "Oats", "100.0");
		String recipe = recipe(coach, "SHARED_WITH_CLIENTS", f);
		add("{\"mealType\":\"DINNER\",\"recipeId\":\"" + recipe + "\",\"servings\":1.5}")
			.andExpect(status().isCreated())
			.andExpect(jsonPath("$.extras[0].kind").value("RECIPE"))
			.andExpect(jsonPath("$.extras[0].name").value("Porridge"))
			.andExpect(jsonPath("$.extras[0].servings").value(1.5))
			.andExpect(jsonPath("$.extras[0].quantityG").value(nullValue()))
			.andExpect(jsonPath("$.extras[0].nutrients.kcal").value(150.0));
	}

	@Test
	void validation() throws Exception {
		Food f = food(coach, "Apple", "52.0");
		Food noPortion = food(coach, "Plain", "50.0");
		Food portion = food(coach, "Egg", "100.0", "30.0");
		String recipe = recipe(coach, "SHARED_WITH_CLIENTS", f);
		String both = "\"foodId\":\"" + f.getId() + "\",\"recipeId\":\"" + recipe + "\"";
		assertField(add("{\"mealType\":\"LUNCH\"," + both + ",\"quantityG\":10}"), "foodId", "ONE_FIELD");
		assertField(add("{\"mealType\":\"LUNCH\",\"quantityG\":10}"), "foodId", "REQUIRED");
		assertField(add("{\"foodId\":\"" + f.getId() + "\",\"quantityG\":10}"), "mealType", "REQUIRED");
		assertField(add(foodBody("LUNCH", f.getId(), "\"quantityG\":10,\"portionCount\":1")), "portionCount",
				"ONE_AMOUNT");
		assertField(add(foodBody("LUNCH", f.getId(), "\"servings\":1")), "quantityG", "REQUIRED");
		assertField(add(foodBody("LUNCH", f.getId(), "\"quantityG\":10,\"servings\":1")), "servings", "NOT_ALLOWED");
		assertField(add(foodBody("LUNCH", noPortion.getId(), "\"portionCount\":1")), "portionCount", "NO_PORTION");
		assertField(add("{\"mealType\":\"LUNCH\",\"recipeId\":\"" + recipe + "\",\"quantityG\":10,\"servings\":1}"),
				"quantityG", "NOT_ALLOWED");
		assertField(add("{\"mealType\":\"LUNCH\",\"recipeId\":\"" + recipe + "\",\"portionCount\":1,\"servings\":1}"),
				"portionCount", "NOT_ALLOWED");
		assertField(add("{\"mealType\":\"LUNCH\",\"recipeId\":\"" + recipe + "\"}"), "servings", "REQUIRED");

		for (String ok : List.of("1", "5000")) {
			add(foodBody("LUNCH", f.getId(), "\"quantityG\":" + ok)).andExpect(status().isCreated());
		}
		for (String bad : List.of("0.9", "5000.1")) {
			assertField(add(foodBody("LUNCH", f.getId(), "\"quantityG\":" + bad)), "quantityG", "OUT_OF_RANGE");
		}
		// Portions: 0.25 x 30 g = 7.5 g and 50 x 30 g = 1500 g are inside 1-5000 g.
		for (String ok : List.of("0.25", "50")) {
			add(foodBody("LUNCH", portion.getId(), "\"portionCount\":" + ok)).andExpect(status().isCreated());
		}
		for (String bad : List.of("0.24", "50.01")) {
			assertField(add(foodBody("LUNCH", portion.getId(), "\"portionCount\":" + bad)), "portionCount",
					"OUT_OF_RANGE");
		}
		for (String ok : List.of("0.25", "20")) {
			add("{\"mealType\":\"LUNCH\",\"recipeId\":\"" + recipe + "\",\"servings\":" + ok + "}")
				.andExpect(status().isCreated());
		}
		for (String bad : List.of("0.24", "20.01")) {
			assertField(add("{\"mealType\":\"LUNCH\",\"recipeId\":\"" + recipe + "\",\"servings\":" + bad + "}"),
					"servings", "OUT_OF_RANGE");
		}
	}

	@Test
	void notAllowedSources() throws Exception {
		AppUser otherCoach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "other@x.test");
		Food others = food(otherCoach, "Theirs", "10.0");
		Food deleted = food(coach, "Gone", "10.0");
		jdbc.update("UPDATE food SET deleted_at = now() WHERE id = ?", deleted.getId());
		Food coachFood = food(coach, "Mine", "10.0");
		Food library = food(null, "Lib", "10.0");
		Food own = food(client, "Own", "10.0");
		String unshared = recipe(coach, "PRIVATE", coachFood);
		String otherRecipe = recipe(otherCoach, "SHARED_WITH_CLIENTS", others);
		assertField(add(foodBody("LUNCH", others.getId(), "\"quantityG\":10")), "foodId", "FOOD_NOT_ALLOWED");
		assertField(add(foodBody("LUNCH", deleted.getId(), "\"quantityG\":10")), "foodId", "FOOD_NOT_ALLOWED");
		assertField(add(foodBody("LUNCH", UUID.randomUUID(), "\"quantityG\":10")), "foodId", "FOOD_NOT_ALLOWED");
		assertField(add("{\"mealType\":\"LUNCH\",\"recipeId\":\"" + unshared + "\",\"servings\":1}"), "recipeId",
				"RECIPE_NOT_ALLOWED");
		assertField(add("{\"mealType\":\"LUNCH\",\"recipeId\":\"" + otherRecipe + "\",\"servings\":1}"), "recipeId",
				"RECIPE_NOT_ALLOWED");
		String shared = recipe(coach, "SHARED_WITH_CLIENTS", coachFood);
		String goneRecipe = recipe(coach, "SHARED_WITH_CLIENTS", coachFood);
		jdbc.update("UPDATE recipe SET deleted_at = now() WHERE id = ?::uuid", goneRecipe);
		assertField(add("{\"mealType\":\"LUNCH\",\"recipeId\":\"" + goneRecipe + "\",\"servings\":1}"),
				"recipeId", "RECIPE_NOT_ALLOWED");
		add("{\"mealType\":\"LUNCH\",\"recipeId\":\"" + shared + "\",\"servings\":1}")
			.andExpect(status().isCreated());
		add(foodBody("LUNCH", coachFood.getId(), "\"quantityG\":10")).andExpect(status().isCreated());

		jdbc.update("UPDATE coach_client SET status = 'ENDED' WHERE client_id = ?", client.getId());
		assertField(add(foodBody("LUNCH", coachFood.getId(), "\"quantityG\":10")), "foodId", "FOOD_NOT_ALLOWED");
		assertField(add("{\"mealType\":\"LUNCH\",\"recipeId\":\"" + shared + "\",\"servings\":1}"), "recipeId",
				"RECIPE_NOT_ALLOWED");
		add(foodBody("LUNCH", library.getId(), "\"quantityG\":10")).andExpect(status().isCreated());
		add(foodBody("LUNCH", own.getId(), "\"quantityG\":10")).andExpect(status().isCreated());
	}

	@Test
	void pausedCoachFoodStillAllowed() throws Exception {
		Food coachFood = food(coach, "Mine", "10.0");
		jdbc.update("UPDATE coach_client SET status = 'PAUSED' WHERE client_id = ?", client.getId());
		add(foodBody("LUNCH", coachFood.getId(), "\"quantityG\":10")).andExpect(status().isCreated());
	}

	@Test
	void endedClientStillLogs() throws Exception {
		Food own = food(client, "Own", "10.0");
		jdbc.update("UPDATE coach_client SET status = 'ENDED' WHERE client_id = ?", client.getId());
		add(foodBody("LUNCH", own.getId(), "\"quantityG\":10")).andExpect(status().isCreated());
		notes(client, TODAY, "{\"notes\":\"fine\"}").andExpect(status().isOk());
	}

	@Test
	void dayFullAt60() throws Exception {
		Food f = food(client, "Own", "10.0");
		for (int i = 0; i < 60; i++) {
			add(foodBody("SNACK", f.getId(), "\"quantityG\":10")).andExpect(status().isCreated());
		}
		assertCode(add(foodBody("SNACK", f.getId(), "\"quantityG\":10")), 409, "DIARY_DAY_FULL");
		assertThat(jdbc.queryForObject("SELECT count(*) FROM food_diary_entry", Integer.class)).isEqualTo(60);
	}

	// ---- patch

	@Test
	void patchRecalculates() throws Exception {
		Food f = food(coach, "Egg", "100.0", "30.0");
		String id = addFood("BREAKFAST", f, "100");
		patchEntry(client, TODAY, id, "{\"quantityG\":50}").andExpect(status().isOk())
			.andExpect(jsonPath("$.extras[0].quantityG").value(50.0))
			.andExpect(jsonPath("$.extras[0].nutrients.kcal").value(50.0));
		patchEntry(client, TODAY, id, "{\"portionCount\":3}").andExpect(status().isOk())
			.andExpect(jsonPath("$.extras[0].quantityG").value(90.0))
			.andExpect(jsonPath("$.extras[0].portionCount").value(3.0))
			.andExpect(jsonPath("$.extras[0].nutrients.kcal").value(90.0));
		patchEntry(client, TODAY, id, "{\"quantityG\":20}").andExpect(status().isOk())
			.andExpect(jsonPath("$.extras[0].portionCount").value(nullValue()));
		assertField(patchEntry(client, TODAY, id, "{\"quantityG\":20,\"portionCount\":1}"), "portionCount",
				"ONE_AMOUNT");
		assertField(patchEntry(client, TODAY, id, "{\"servings\":1}"), "servings", "NOT_ALLOWED");
		assertField(patchEntry(client, TODAY, id, "{}"), "mealType", "REQUIRED");
		assertField(patchEntry(client, TODAY, id, "{\"quantityG\":0.9}"), "quantityG", "OUT_OF_RANGE");

		String recipe = recipe(coach, "SHARED_WITH_CLIENTS", food(coach, "Oats", "100.0"));
		String rid = json.readTree(add("{\"mealType\":\"DINNER\",\"recipeId\":\"" + recipe + "\",\"servings\":1}")
			.andReturn()
			.getResponse()
			.getContentAsString()).get("extras").get(1).get("id").asString();
		patchEntry(client, TODAY, rid, "{\"servings\":2}").andExpect(status().isOk())
			.andExpect(jsonPath("$.extras[1].nutrients.kcal").value(200.0));
		assertField(patchEntry(client, TODAY, rid, "{\"quantityG\":5}"), "quantityG", "NOT_ALLOWED");
	}

	@Test
	void patchMoveAppendsToNewType() throws Exception {
		Food f = food(coach, "Apple", "50.0");
		String a = addFood("SNACK", f, "10");
		String b = addFood("LUNCH", f, "20");
		patchEntry(client, TODAY, b, "{\"mealType\":\"SNACK\"}").andExpect(status().isOk())
			.andExpect(jsonPath("$.extras[0].id").value(a))
			.andExpect(jsonPath("$.extras[1].id").value(b));
		assertThat(jdbc.queryForObject("SELECT position FROM food_diary_entry WHERE id = ?::uuid", Integer.class, b))
			.isEqualTo(1);
		assertThat(jdbc.queryForObject("SELECT meal_type FROM food_diary_entry WHERE id = ?::uuid", String.class, b))
			.isEqualTo("SNACK");
	}

	@Test
	void lockedEntry() throws Exception {
		Food f = food(coach, "Apple", "50.0");
		String id = addFood("SNACK", f, "100");
		mockMvc.perform(auth(delete("/api/v1/foods/" + f.getId()), coach)).andExpect(status().is2xxSuccessful());
		day(TODAY).andExpect(jsonPath("$.extras[0].editable").value(false));
		assertCode(patchEntry(client, TODAY, id, "{\"quantityG\":10}"), 409, "DIARY_ENTRY_LOCKED");
		patchEntry(client, TODAY, id, "{\"mealType\":\"LUNCH\"}").andExpect(status().isOk())
			.andExpect(jsonPath("$.extras[0].mealType").value("LUNCH"))
			.andExpect(jsonPath("$.extras[0].name").value("Apple"))
			.andExpect(jsonPath("$.extras[0].nutrients.kcal").value(50.0));
		deleteEntry(client, TODAY, id).andExpect(status().isOk()).andExpect(jsonPath("$.extras", hasSize(0)));
	}

	@Test
	void deletingUsedFoodAllowed() throws Exception {
		Food f = food(client, "Own", "50.0");
		addFood("SNACK", f, "100");
		mockMvc.perform(auth(delete("/api/v1/foods/" + f.getId()), client)).andExpect(status().is2xxSuccessful());
		day(TODAY).andExpect(jsonPath("$.extras[0].name").value("Own"))
			.andExpect(jsonPath("$.extras[0].nutrients.kcal").value(50.0))
			.andExpect(jsonPath("$.totals.eaten.kcal").value(50.0));
	}

	@Test
	void entryOfOtherDayOrClient404() throws Exception {
		Food f = food(client, "Own", "50.0");
		String id = addFood("SNACK", f, "100");
		assertCode(patchEntry(client, "2026-11-17", id, "{\"quantityG\":10}"), 404, "DIARY_ENTRY_NOT_FOUND");
		assertCode(deleteEntry(client, "2026-11-17", id), 404, "DIARY_ENTRY_NOT_FOUND");
		assertCode(patchEntry(client, TODAY, UUID.randomUUID(), "{\"quantityG\":10}"), 404, "DIARY_ENTRY_NOT_FOUND");
		AppUser other = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "other@x.test");
		mockMvc
			.perform(auth(delete("/api/v1/clients/" + client.getId() + "/diary/" + TODAY + "/entries/" + id), other))
			.andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("CLIENT_NOT_FOUND"));
		// An entry of another client's diary on the same date is not found under this client.
		UUID otherDiary = UUID.randomUUID();
		jdbc.update("INSERT INTO food_diary (id, client_id, date) VALUES (?, ?, ?::date)", otherDiary, other.getId(),
				TODAY);
		UUID foreign = UUID.randomUUID();
		jdbc.update("""
				INSERT INTO food_diary_entry (id, diary_id, meal_type, position, kind, name, quantity_g, kcal,
				protein_g, carbs_g, fat_g, fibre_g, logged_at) VALUES (?, ?, 'SNACK', 0, 'FOOD', 'X', 1.0, 1.0, 1.0,
				1.0, 1.0, 1.0, now())""", foreign, otherDiary);
		assertCode(deleteEntry(client, TODAY, foreign), 404, "DIARY_ENTRY_NOT_FOUND");
	}

	@Test
	void deleteEntryReturnsDay() throws Exception {
		Food f = food(client, "Own", "50.0");
		String id = addFood("SNACK", f, "100");
		deleteEntry(client, TODAY, id).andExpect(status().isOk())
			.andExpect(jsonPath("$.extras", hasSize(0)))
			.andExpect(jsonPath("$.totals.eaten.kcal").value(0.0));
	}

	// ---- window, roles, notes

	@Test
	void windowEnforced() throws Exception {
		Food f = food(client, "Own", "50.0");
		String id = addFood("SNACK", f, "100");
		for (String date : List.of("2026-11-10", "2026-11-19")) {
			assertCode(add(client, date, foodBody("SNACK", f.getId(), "\"quantityG\":10")), 409, "DAY_NOT_LOGGABLE");
			assertCode(patchEntry(client, date, id, "{\"mealType\":\"LUNCH\"}"), 409, "DAY_NOT_LOGGABLE");
			assertCode(deleteEntry(client, date, id), 409, "DAY_NOT_LOGGABLE");
			assertCode(notes(client, date, "{\"notes\":\"x\"}"), 409, "DAY_NOT_LOGGABLE");
		}
		add(client, "2026-11-11", foodBody("SNACK", f.getId(), "\"quantityG\":10")).andExpect(status().isCreated());
	}

	@Test
	void coachAndAdminWrites403() throws Exception {
		Food f = food(coach, "Apple", "50.0");
		AppUser admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "admin@x.test");
		String id = addFood("SNACK", f, "100");
		for (AppUser actor : List.of(coach, admin)) {
			assertCode(add(actor, TODAY, foodBody("SNACK", f.getId(), "\"quantityG\":10")), 403, "FORBIDDEN");
			assertCode(patchEntry(actor, TODAY, id, "{\"mealType\":\"LUNCH\"}"), 403, "FORBIDDEN");
			assertCode(deleteEntry(actor, TODAY, id), 403, "FORBIDDEN");
			assertCode(notes(actor, TODAY, "{\"notes\":\"x\"}"), 403, "FORBIDDEN");
		}
	}

	@Test
	void serviceRejectsActiveCoach() {
		var asCoach = new com.anafitlab.backend.common.security.CurrentUser(coach.getId(), Role.COACH);
		var request = new com.anafitlab.backend.nutrition.dto.DiaryNotesRequest("x");
		org.assertj.core.api.Assertions
			.assertThatThrownBy(() -> service.saveNotes(asCoach, client.getId(), java.time.LocalDate.parse(TODAY),
					request.notes(), "en"))
			.isInstanceOfSatisfying(com.anafitlab.backend.common.error.ApiException.class,
					e -> assertThat(e.code()).isEqualTo("CLIENT_NOT_FOUND"));
	}

	@Test
	void recipeSnapshotOverflowIsOutOfRange() throws Exception {
		String recipe = recipe(coach, "SHARED_WITH_CLIENTS", food(coach, "Oats", "100.0"));
		jdbc.update("UPDATE recipe SET kcal = 6000 WHERE id = ?::uuid", recipe);
		String body = "{\"mealType\":\"DINNER\",\"recipeId\":\"" + recipe + "\",\"servings\":";
		assertField(add(body + "20}"), "servings", "OUT_OF_RANGE");
		String id = json.readTree(add(body + "16}").andExpect(status().isCreated())
			.andReturn()
			.getResponse()
			.getContentAsString()).get("extras").get(0).get("id").asString();
		assertField(patchEntry(client, TODAY, id, "{\"servings\":20}"), "servings", "OUT_OF_RANGE");
		day(TODAY).andExpect(jsonPath("$.extras[0].servings").value(16.0));
	}

	@Test
	void lockedRecipeEntries() throws Exception {
		Food f = food(coach, "Oats", "100.0");
		for (String how : List.of("unshare", "delete", "ended")) {
			jdbc.update("DELETE FROM food_diary");
			jdbc.update("UPDATE coach_client SET status = 'ACTIVE' WHERE client_id = ?", client.getId());
			loggedIds.clear();
			String recipe = recipe(coach, "SHARED_WITH_CLIENTS", f);
			add("{\"mealType\":\"DINNER\",\"recipeId\":\"" + recipe + "\",\"servings\":1}")
				.andExpect(status().isCreated());
			String id = jdbc.queryForObject("SELECT id::text FROM food_diary_entry", String.class);
			switch (how) {
				case "unshare" -> jdbc.update("UPDATE recipe SET visibility = 'PRIVATE' WHERE id = ?::uuid", recipe);
				case "delete" -> jdbc.update("UPDATE recipe SET deleted_at = now() WHERE id = ?::uuid", recipe);
				default -> jdbc.update("UPDATE coach_client SET status = 'ENDED' WHERE client_id = ?", client.getId());
			}
			day(TODAY).andExpect(jsonPath("$.extras[0].editable").value(false));
			assertCode(patchEntry(client, TODAY, id, "{\"servings\":2}"), 409, "DIARY_ENTRY_LOCKED");
			patchEntry(client, TODAY, id, "{\"mealType\":\"LUNCH\"}").andExpect(status().isOk())
				.andExpect(jsonPath("$.extras[0].mealType").value("LUNCH"));
			assertField(add("{\"mealType\":\"LUNCH\",\"recipeId\":\"" + recipe + "\",\"servings\":1}"), "recipeId",
					"RECIPE_NOT_ALLOWED");
		}
	}

	@Test
	void lockedCoachFoodAfterEnded() throws Exception {
		Food f = food(coach, "Apple", "50.0");
		String id = addFood("SNACK", f, "100");
		jdbc.update("UPDATE coach_client SET status = 'ENDED' WHERE client_id = ?", client.getId());
		day(TODAY).andExpect(jsonPath("$.extras[0].editable").value(false));
		assertCode(patchEntry(client, TODAY, id, "{\"quantityG\":10}"), 409, "DIARY_ENTRY_LOCKED");
		patchEntry(client, TODAY, id, "{\"mealType\":\"LUNCH\"}").andExpect(status().isOk());
	}

	@Test
	void notes() throws Exception {
		notes(client, TODAY, "{\"notes\":\"  felt good  \"}").andExpect(status().isOk())
			.andExpect(jsonPath("$.notes").value("felt good"));
		day(TODAY).andExpect(jsonPath("$.notes").value("felt good"));
		notes(client, TODAY, "{\"notes\":\"   \"}").andExpect(status().isOk())
			.andExpect(jsonPath("$.notes").value(nullValue()));
		notes(client, TODAY, "{\"notes\":\"again\"}").andExpect(status().isOk());
		notes(client, TODAY, "{\"notes\":null}").andExpect(status().isOk())
			.andExpect(jsonPath("$.notes").value(nullValue()));
		notes(client, TODAY, "{\"notes\":\"" + "a".repeat(1000) + "\"}").andExpect(status().isOk());
		assertField(notes(client, TODAY, "{\"notes\":\"" + "a".repeat(1001) + "\"}"), "notes", "OUT_OF_RANGE");
		// A blank note on a day without a diary row creates none.
		notes(client, "2026-11-17", "{\"notes\":\" \"}").andExpect(status().isOk());
		assertThat(jdbc.queryForObject("SELECT count(*) FROM food_diary WHERE date = '2026-11-17'", Integer.class))
			.isZero();
	}

	@Test
	void firstWritesRace() throws Exception {
		Food f = food(client, "Own", "50.0");
		Runnable post = () -> {
			try {
				add(foodBody("SNACK", f.getId(), "\"quantityG\":10")).andExpect(status().isCreated());
			}
			catch (Exception e) {
				throw new IllegalStateException(e);
			}
		};
		List<Throwable> outcomes = RowLockRace.runAll(dataSource, "SELECT id FROM app_user WHERE id = ? FOR UPDATE",
				client.getId(), post, post);
		assertThat(outcomes).containsOnlyNulls();
		assertThat(jdbc.queryForObject("SELECT count(*) FROM food_diary WHERE client_id = ?", Integer.class,
				client.getId()))
			.isEqualTo(1);
		assertThat(jdbc.queryForObject("SELECT count(*) FROM food_diary_entry", Integer.class)).isEqualTo(2);
		assertThat(jdbc.queryForList("SELECT position FROM food_diary_entry ORDER BY position", Integer.class))
			.containsExactly(0, 1);
	}

}
