package com.anafitlab.backend.nutrition;

import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.contains;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.ArrayList;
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
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.nutrition.entity.Food;
import com.anafitlab.backend.nutrition.entity.FoodSource;
import com.anafitlab.backend.nutrition.repository.FoodRepository;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.TestFixtures;

import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;

class RecipesTest extends IntegrationTestBase {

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

	private AppUser coach(String email) {
		return fixtures.user(Role.COACH, UserStatus.ACTIVE, email);
	}

	private AppUser client(String email) {
		return fixtures.user(Role.CLIENT, UserStatus.ACTIVE, email);
	}

	private Food food(AppUser owner, String name, String kcal, String protein, String carbs, String fat, String fibre,
			String portionName, String portionG) {
		Food f = new Food();
		f.setOwnerId(owner.getId());
		f.setSource(owner.getRole() == Role.COACH ? FoodSource.COACH : FoodSource.CLIENT);
		f.setName(name);
		f.setKcal100g(new BigDecimal(kcal));
		f.setProtein100g(new BigDecimal(protein));
		f.setCarbs100g(new BigDecimal(carbs));
		f.setFat100g(new BigDecimal(fat));
		f.setFibre100g(fibre == null ? null : new BigDecimal(fibre));
		f.setPortionName(portionName);
		f.setPortionG(portionG == null ? null : new BigDecimal(portionG));
		return foods.saveAndFlush(f);
	}

	private Food plain(AppUser owner, String name) {
		return food(owner, name, "100.0", "10.0", "10.0", "1.0", null, null, null);
	}

	private UUID libraryId(String name) {
		return jdbc.queryForObject("SELECT id FROM food WHERE source = 'SYSTEM' AND name = ?", UUID.class, name);
	}

	private static String grams(Object foodId, String g) {
		return "{\"foodId\":\"" + foodId + "\",\"quantityG\":" + g + "}";
	}

	private static String portions(Object foodId, String n) {
		return "{\"foodId\":\"" + foodId + "\",\"portionCount\":" + n + "}";
	}

	private static String body(String title, int servings, String visibility, String... ingredients) {
		return "{\"title\":\"" + title + "\",\"servings\":" + servings + ",\"visibility\":\"" + visibility
				+ "\",\"ingredients\":[" + String.join(",", ingredients) + "]}";
	}

	private MockHttpServletRequestBuilder auth(MockHttpServletRequestBuilder b, AppUser actor, String lang) {
		b.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor));
		if (lang != null) {
			b.header(HttpHeaders.ACCEPT_LANGUAGE, lang);
		}
		return b;
	}

	private ResultActions create(AppUser actor, String json) throws Exception {
		return create(actor, json, null);
	}

	private ResultActions create(AppUser actor, String json, String lang) throws Exception {
		return mockMvc.perform(auth(post("/api/v1/recipes"), actor, lang).contentType(MediaType.APPLICATION_JSON).content(json));
	}

	private ResultActions update(AppUser actor, Object id, String json, String lang) throws Exception {
		return mockMvc.perform(auth(put("/api/v1/recipes/" + id), actor, lang).contentType(MediaType.APPLICATION_JSON).content(json));
	}

	private ResultActions read(AppUser actor, Object id, String lang) throws Exception {
		return mockMvc.perform(auth(get("/api/v1/recipes/" + id), actor, lang));
	}

	private ResultActions remove(AppUser actor, Object id) throws Exception {
		return mockMvc.perform(auth(delete("/api/v1/recipes/" + id), actor, null));
	}

	private ResultActions list(AppUser actor, String... params) throws Exception {
		MockHttpServletRequestBuilder request = auth(get("/api/v1/recipes"), actor, null);
		for (int i = 0; i < params.length; i += 2) {
			request.param(params[i], params[i + 1]);
		}
		return mockMvc.perform(request);
	}

	private String createdId(AppUser actor, String json) throws Exception {
		String response = create(actor, json).andExpect(status().isCreated()).andReturn().getResponse().getContentAsString();
		JsonNode node = this.json.readTree(response);
		return node.get("id").asString();
	}

	private void assertFieldCode(ResultActions result, String field, String code) throws Exception {
		result.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("VALIDATION_FAILED"))
			.andExpect(jsonPath("$.errors[?(@.field=='" + field + "')].code").value(hasItem(code)));
	}

	private String simple(String title, String visibility, Food f) {
		return body(title, 1, visibility, grams(f.getId(), "100"));
	}

	// ---- access

	@Test
	void requiresAuthentication() throws Exception {
		mockMvc.perform(get("/api/v1/recipes")).andExpect(status().isUnauthorized());
	}

	@Test
	void adminForbidden() throws Exception {
		AppUser admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "a@x.test");
		list(admin).andExpect(status().isForbidden());
		create(admin, "{}").andExpect(status().isForbidden());
	}

	@Test
	void clientCannotWrite() throws Exception {
		AppUser client = client("k@x.test");
		UUID id = UUID.randomUUID();
		create(client, "{}").andExpect(status().isForbidden());
		update(client, id, "{}", null).andExpect(status().isForbidden());
		remove(client, id).andExpect(status().isForbidden());
	}

	// ---- create and calculate

	@Test
	void coachCreatesRecipe() throws Exception {
		AppUser coach = coach("c@x.test");
		Food own = food(coach, "Oats", "389.0", "16.9", "66.3", "6.9", "10.6", null, null);
		create(coach, body("Porridge", 2, "PRIVATE", grams(own.getId(), "80"), portions(libraryId("Whole egg"), "1")))
			.andExpect(status().isCreated())
			.andExpect(jsonPath("$.language").value("en"))
			.andExpect(jsonPath("$.ingredients", hasSize(2)))
			.andExpect(jsonPath("$.ingredients[0].kcal").value(311.2))
			.andExpect(jsonPath("$.ingredients[0].proteinG").value(13.5))
			.andExpect(jsonPath("$.ingredients[0].foodOwner").value("OWN"))
			.andExpect(jsonPath("$.ingredients[1].kcal").value(71.5))
			.andExpect(jsonPath("$.ingredients[1].quantityG").value(50.0))
			.andExpect(jsonPath("$.ingredients[1].portionCount").value(1.0))
			.andExpect(jsonPath("$.kcal").value(191.4))
			.andExpect(jsonPath("$.proteinG").value(9.9))
			.andExpect(jsonPath("$.carbsG").value(26.7))
			.andExpect(jsonPath("$.fatG").value(5.2))
			.andExpect(jsonPath("$.fibreG").value(4.3));
		assertEquals(new BigDecimal("191.4"), jdbc.queryForObject("SELECT kcal FROM recipe", BigDecimal.class));
		assertEquals(new BigDecimal("311.2"), jdbc.queryForObject(
				"SELECT kcal FROM recipe_ingredient WHERE position = 1", BigDecimal.class));
		assertEquals(2, jdbc.queryForObject("SELECT count(*) FROM recipe_ingredient", Integer.class));
	}

	@Test
	void languageFromRequest() throws Exception {
		AppUser coach = coach("c@x.test");
		Food f = plain(coach, "A");
		String id = createdIdLang(coach, simple("T", "PRIVATE", f), "ro");
		update(coach, id, simple("T2", "PRIVATE", f), "en").andExpect(status().isOk())
			.andExpect(jsonPath("$.language").value("ro"))
			.andExpect(jsonPath("$.title").value("T2"));
	}

	private String createdIdLang(AppUser actor, String json, String lang) throws Exception {
		ResultActions r = create(actor, json, lang).andExpect(status().isCreated())
			.andExpect(jsonPath("$.language").value(lang));
		return this.json.readTree(r.andReturn().getResponse().getContentAsString()).get("id").asString();
	}

	@Test
	void ingredientNamesFollowLanguage() throws Exception {
		AppUser coach = coach("c@x.test");
		String id = createdId(coach, body("T", 1, "PRIVATE", grams(libraryId("Whole egg"), "100")));
		read(coach, id, "ro").andExpect(status().isOk())
			.andExpect(jsonPath("$.ingredients[0].foodName").value("Ou întreg"))
			.andExpect(jsonPath("$.ingredients[0].foodOwner").value("LIBRARY"))
			.andExpect(jsonPath("$.ingredients[0].foodDeleted").value(false));
		read(coach, id, "en").andExpect(jsonPath("$.ingredients[0].foodName").value("Whole egg"));
	}

	@Test
	void portionsStoreGrams() throws Exception {
		AppUser coach = coach("c@x.test");
		Food f = food(coach, "Bun", "250.0", "8.0", "50.0", "2.0", null, "bun", "50.0");
		create(coach, body("T", 1, "PRIVATE", portions(f.getId(), "2")))
			.andExpect(status().isCreated())
			.andExpect(jsonPath("$.ingredients[0].quantityG").value(100.0))
			.andExpect(jsonPath("$.ingredients[0].portionCount").value(2.0))
			.andExpect(jsonPath("$.ingredients[0].portionName").value("bun"))
			.andExpect(jsonPath("$.ingredients[0].portionG").value(50.0));
		assertEquals(new BigDecimal("2.00"), jdbc.queryForObject("SELECT portion_count FROM recipe_ingredient", BigDecimal.class));
	}

	// ---- validation

	@Test
	void validationCodes() throws Exception {
		AppUser coach = coach("c@x.test");
		Food f = plain(coach, "A");
		Food noPortion = plain(coach, "B");
		String ok = grams(f.getId(), "10");
		assertFieldCode(create(coach, body("  ", 1, "PRIVATE", ok)), "title", "REQUIRED");
		assertFieldCode(create(coach, body("a".repeat(121), 1, "PRIVATE", ok)), "title", "TOO_LONG");
		assertFieldCode(create(coach, body("T", 0, "PRIVATE", ok)), "servings", "OUT_OF_RANGE");
		assertFieldCode(create(coach, body("T", 1, "PRIVATE")), "ingredients", "REQUIRED");
		List<String> many = new ArrayList<>();
		for (int i = 0; i < 51; i++) {
			many.add(ok);
		}
		assertFieldCode(create(coach, body("T", 1, "PRIVATE", many.toArray(new String[0]))), "ingredients", "TOO_MANY");
		assertFieldCode(create(coach, body("T", 1, "PRIVATE", "{\"foodId\":\"" + f.getId() + "\"}")),
				"ingredients[0].quantityG", "REQUIRED");
		assertFieldCode(create(coach, body("T", 1, "PRIVATE",
				"{\"foodId\":\"" + f.getId() + "\",\"quantityG\":10,\"portionCount\":1}")),
				"ingredients[0].portionCount", "ONE_AMOUNT");
		assertFieldCode(create(coach, body("T", 1, "PRIVATE", portions(noPortion.getId(), "1"))),
				"ingredients[0].portionCount", "NO_PORTION");
		assertFieldCode(create(coach, body("T", 1, "PRIVATE", grams(f.getId(), "5001"))),
				"ingredients[0].quantityG", "OUT_OF_RANGE");
	}

	@Test
	void portionGramsOverLimit() throws Exception {
		AppUser coach = coach("c@x.test");
		Food f = food(coach, "Big", "100.0", "1.0", "1.0", "1.0", null, "lump", "2000.0");
		assertFieldCode(create(coach, body("T", 1, "PRIVATE", portions(f.getId(), "3"))),
				"ingredients[0].portionCount", "OUT_OF_RANGE");
	}

	@Test
	void foodNotAllowed() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser other = coach("o@x.test");
		AppUser client = client("k@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		Food clientFood = plain(client, "Mine");
		Food otherFood = plain(other, "Theirs");
		Food ok = plain(coach, "Ok");
		create(coach, body("T", 1, "PRIVATE", grams(clientFood.getId(), "10"), grams(ok.getId(), "10"),
				grams(otherFood.getId(), "10"), grams(UUID.randomUUID(), "10")))
			.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[?(@.code=='FOOD_NOT_ALLOWED')].field")
				.value(contains("ingredients[0].foodId", "ingredients[2].foodId", "ingredients[3].foodId")));
	}

	// ---- limits

	@Test
	void largestRecipeFits() throws Exception {
		AppUser coach = coach("c@x.test");
		Food f = food(coach, "Oil", "900.0", "0.0", "0.0", "100.0", null, null, null);
		String[] items = new String[50];
		for (int i = 0; i < 50; i++) {
			items[i] = grams(f.getId(), "5000");
		}
		create(coach, body("Huge", 1, "PRIVATE", items)).andExpect(status().isCreated())
			.andExpect(jsonPath("$.kcal").value(2250000.0))
			.andExpect(jsonPath("$.fatG").value(250000.0));
	}

	// ---- visibility

	@Test
	void coachSeesOnlyOwnRecipes() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser other = coach("o@x.test");
		String id = createdId(other, simple("Theirs", "SHARED_WITH_CLIENTS", plain(other, "F")));
		list(coach).andExpect(jsonPath("$.items", hasSize(0)));
		read(coach, id, null).andExpect(status().isNotFound()).andExpect(jsonPath("$.code").value("RECIPE_NOT_FOUND"));
		update(coach, id, simple("X", "PRIVATE", plain(coach, "G")), null).andExpect(status().isNotFound());
		remove(coach, id).andExpect(status().isNotFound());
	}

	@Test
	void clientSeesCoachSharedRecipes() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("k@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		Food f = plain(coach, "F");
		String shared = createdId(coach, simple("Shared", "SHARED_WITH_CLIENTS", f));
		String priv = createdId(coach, simple("Private", "PRIVATE", f));
		list(client).andExpect(status().isOk())
			.andExpect(jsonPath("$.items", hasSize(1)))
			.andExpect(jsonPath("$.items[0].title").value("Shared"));
		read(client, shared, null).andExpect(status().isOk())
			.andExpect(jsonPath("$.ingredients[0].foodOwner").value("COACH"));
		read(client, priv, null).andExpect(status().isNotFound());
	}

	@Test
	void pausedClientStillReads() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("k@x.test");
		fixtures.link(coach, client, RelationshipStatus.PAUSED);
		String id = createdId(coach, simple("Shared", "SHARED_WITH_CLIENTS", plain(coach, "F")));
		list(client).andExpect(jsonPath("$.items", hasSize(1)));
		read(client, id, null).andExpect(status().isOk());
	}

	@Test
	void endedClientSeesNothing() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("k@x.test");
		fixtures.link(coach, client, RelationshipStatus.ENDED);
		String id = createdId(coach, simple("Shared", "SHARED_WITH_CLIENTS", plain(coach, "F")));
		list(client).andExpect(jsonPath("$.items", hasSize(0)));
		read(client, id, null).andExpect(status().isNotFound());
	}

	@Test
	void clientWithoutCoachSeesNothing() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("k@x.test");
		String id = createdId(coach, simple("Shared", "SHARED_WITH_CLIENTS", plain(coach, "F")));
		list(client).andExpect(status().isOk()).andExpect(jsonPath("$.items", hasSize(0)))
			.andExpect(jsonPath("$.totalItems").value(0));
		read(client, id, null).andExpect(status().isNotFound());
	}

	@Test
	void otherCoachSharedRecipeHidden() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser other = coach("o@x.test");
		AppUser client = client("k@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String id = createdId(other, simple("Theirs", "SHARED_WITH_CLIENTS", plain(other, "F")));
		list(client).andExpect(jsonPath("$.items", hasSize(0)));
		read(client, id, null).andExpect(status().isNotFound());
	}

	// ---- search and paging

	@Test
	void searchTitleCaseAndDiacriticInsensitive() throws Exception {
		AppUser coach = coach("c@x.test");
		Food f = plain(coach, "F");
		createdId(coach, simple("Sărmăluțe cu mămăligă", "PRIVATE", f));
		createdId(coach, simple("Other", "PRIVATE", f));
		for (String q : List.of("SARMALUTE", "sărmăluțe", "mamaliga")) {
			list(coach, "q", q).andExpect(jsonPath("$.items", hasSize(1)))
				.andExpect(jsonPath("$.items[0].title").value("Sărmăluțe cu mămăligă"));
		}
	}

	@Test
	void searchEscapesLikeCharacters() throws Exception {
		AppUser coach = coach("c@x.test");
		Food f = plain(coach, "F");
		createdId(coach, simple("100% good", "PRIVATE", f));
		createdId(coach, simple("1000 good", "PRIVATE", f));
		createdId(coach, simple("a_b", "PRIVATE", f));
		createdId(coach, simple("axb", "PRIVATE", f));
		list(coach, "q", "0%").andExpect(jsonPath("$.items", hasSize(1)));
		list(coach, "q", "a_b").andExpect(jsonPath("$.items", hasSize(1)));
	}

	@Test
	void updateMovesUpdatedAtEvenIfOnlyIngredientOrderChanges() throws Exception {
		AppUser coach = coach("c@x.test");
		Food a = plain(coach, "A");
		Food b = plain(coach, "B");
		String id = createdId(coach, body("First", 1, "PRIVATE", grams(a.getId(), "100"), grams(b.getId(), "100")));
		Thread.sleep(5);
		createdId(coach, simple("Second", "PRIVATE", a));
		list(coach).andExpect(jsonPath("$.items[0].title").value("Second"));
		Instant original = Instant.parse(json.readTree(read(coach, id, null).andReturn().getResponse().getContentAsString())
			.get("updatedAt").asString());
		Thread.sleep(5);

		String response = update(coach, id, body("First", 1, "PRIVATE", grams(b.getId(), "100"), grams(a.getId(), "100")), null)
			.andExpect(status().isOk()).andReturn().getResponse().getContentAsString();

		Instant updated = Instant.parse(json.readTree(response).get("updatedAt").asString());
		assertTrue(updated.isAfter(original));
		list(coach).andExpect(jsonPath("$.items[0].title").value("First"));
	}

	@Test
	void orderNewestFirstWithoutQuery() throws Exception {
		AppUser coach = coach("c@x.test");
		Food f = plain(coach, "F");
		createdId(coach, simple("Banana", "PRIVATE", f));
		Thread.sleep(5);
		createdId(coach, simple("Apple", "PRIVATE", f));
		list(coach).andExpect(jsonPath("$.items[*].title").value(contains("Apple", "Banana")));
	}

	@Test
	void orderByTitleWithQuery() throws Exception {
		AppUser coach = coach("c@x.test");
		Food f = plain(coach, "F");
		createdId(coach, simple("Zeta soup", "PRIVATE", f));
		Thread.sleep(5);
		createdId(coach, simple("alpha soup", "PRIVATE", f));
		list(coach, "q", "soup").andExpect(jsonPath("$.items[*].title").value(contains("alpha soup", "Zeta soup")));
	}

	@Test
	void pagination() throws Exception {
		AppUser coach = coach("c@x.test");
		Food f = plain(coach, "F");
		for (int i = 0; i < 25; i++) {
			createdId(coach, simple("R" + i, "PRIVATE", f));
		}
		list(coach, "size", "20").andExpect(jsonPath("$.items", hasSize(20)))
			.andExpect(jsonPath("$.totalItems").value(25))
			.andExpect(jsonPath("$.totalPages").value(2));
		list(coach, "size", "20", "page", "1").andExpect(jsonPath("$.items", hasSize(5)));
	}

	// ---- update and delete

	@Test
	void updateReplacesIngredients() throws Exception {
		AppUser coach = coach("c@x.test");
		Food a = plain(coach, "A");
		Food b = plain(coach, "B");
		Food c = plain(coach, "C");
		String id = createdId(coach, body("T", 1, "PRIVATE", grams(a.getId(), "100"), grams(b.getId(), "100"), grams(c.getId(), "100")));
		update(coach, id, body("T", 1, "PRIVATE", grams(b.getId(), "200")), null).andExpect(status().isOk())
			.andExpect(jsonPath("$.ingredients", hasSize(1)))
			.andExpect(jsonPath("$.ingredients[0].foodId").value(b.getId().toString()))
			.andExpect(jsonPath("$.kcal").value(200.0));
		assertEquals(1, jdbc.queryForObject("SELECT count(*) FROM recipe_ingredient", Integer.class));
		assertEquals(new BigDecimal("200.0"), jdbc.queryForObject("SELECT kcal FROM recipe", BigDecimal.class));
	}

	@Test
	void deleteIsSoft() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("k@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		Food f = plain(coach, "F");
		String id = createdId(coach, simple("Shared", "SHARED_WITH_CLIENTS", f));
		remove(coach, id).andExpect(status().isNoContent());
		assertEquals(1, jdbc.queryForObject("SELECT count(*) FROM recipe WHERE deleted_at IS NOT NULL", Integer.class));
		assertEquals(1, jdbc.queryForObject("SELECT count(*) FROM recipe_ingredient", Integer.class));
		list(coach).andExpect(jsonPath("$.items", hasSize(0)));
		list(client).andExpect(jsonPath("$.items", hasSize(0)));
		read(coach, id, null).andExpect(status().isNotFound());
		read(client, id, null).andExpect(status().isNotFound());
		update(coach, id, simple("X", "PRIVATE", f), null).andExpect(status().isNotFound());
		remove(coach, id).andExpect(status().isNotFound());
	}

}
