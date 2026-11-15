package com.anafitlab.backend.nutrition;

import static org.hamcrest.Matchers.everyItem;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.is;
import static org.hamcrest.Matchers.not;
import static org.hamcrest.Matchers.hasItem;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.MvcResult;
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

import tools.jackson.databind.ObjectMapper;

class FoodLibraryTest extends IntegrationTestBase {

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

	private AppUser ro(AppUser user) {
		fixtures.setLocale(user, "ro");
		return user;
	}

	private AppUser enUser(AppUser user) {
		fixtures.setLocale(user, "en");
		return user;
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

	private ResultActions list(AppUser actor, String... params) throws Exception {
		MockHttpServletRequestBuilder request = get("/api/v1/foods").header(HttpHeaders.AUTHORIZATION,
				fixtures.bearer(actor));
		for (int i = 0; i < params.length; i += 2) {
			request.param(params[i], params[i + 1]);
		}
		return mockMvc.perform(request);
	}

	private ResultActions copy(AppUser actor, Object id) throws Exception {
		return mockMvc.perform(post("/api/v1/foods/" + id + "/copy").header(HttpHeaders.AUTHORIZATION,
				fixtures.bearer(actor)));
	}

	private UUID libraryId(String name) {
		return jdbc.queryForObject("SELECT id FROM food WHERE source = 'SYSTEM' AND name = ?", UUID.class, name);
	}

	@Test
	void allScopeIncludesLibraryForCoachAndClient() throws Exception {
		for (AppUser u : List.of(coach("c@x.test"), client("k@x.test"))) {
			list(u, "q", "Whole egg").andExpect(status().isOk())
				.andExpect(jsonPath("$.items", hasSize(1)))
				.andExpect(jsonPath("$.items[0].owner").value("LIBRARY"));
		}
	}

	@Test
	void coachWithClientIdStillSeesLibrary() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("k@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		list(coach, "clientId", client.getId().toString(), "q", "Whole egg").andExpect(status().isOk())
			.andExpect(jsonPath("$.items", hasSize(1)));
	}

	@Test
	void mineScopeExcludesLibrary() throws Exception {
		list(coach("c@x.test"), "scope", "MINE", "q", "egg").andExpect(status().isOk())
			.andExpect(jsonPath("$.items", hasSize(0)));
	}

	@Test
	void libraryScopeListsOnlyLibrary() throws Exception {
		AppUser coach = coach("c@x.test");
		food(coach, "Egg muffin");
		list(coach, "scope", "LIBRARY", "q", "egg").andExpect(status().isOk())
			.andExpect(jsonPath("$.items[*].name", hasItem("Whole egg")))
			.andExpect(jsonPath("$.items[*].owner", everyItem(is("LIBRARY"))))
			.andExpect(jsonPath("$.items[*].name", not(hasItem("Egg muffin"))));
		list(coach("d@x.test"), "scope", "LIBRARY", "size", "100").andExpect(status().isOk())
			.andExpect(jsonPath("$.totalItems").value(166));
	}

	@Test
	void romanianUserSeesRomanianNames() throws Exception {
		list(ro(coach("c@x.test")), "q", "Whole egg").andExpect(jsonPath("$.items[0].name").value("Ou întreg"))
			.andExpect(jsonPath("$.items[0].portionName").value("ou"));
		list(coach("d@x.test"), "q", "Whole egg").andExpect(jsonPath("$.items[0].name").value("Whole egg"))
			.andExpect(jsonPath("$.items[0].portionName").value("egg"));
	}

	private ResultActions listWithLanguage(AppUser actor, String language, String q) throws Exception {
		MockHttpServletRequestBuilder request = get("/api/v1/foods").param("q", q)
			.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor));
		if (language != null) {
			request.header(HttpHeaders.ACCEPT_LANGUAGE, language);
		}
		return mockMvc.perform(request);
	}

	@Test
	void acceptLanguageChoosesFoodNames() throws Exception {
		listWithLanguage(enUser(coach("c@x.test")), "ro", "Whole egg")
			.andExpect(jsonPath("$.items[0].name").value("Ou întreg"));
		listWithLanguage(ro(coach("d@x.test")), "en", "Whole egg")
			.andExpect(jsonPath("$.items[0].name").value("Whole egg"));
	}

	@Test
	void savedLocaleUsedWithoutAcceptLanguage() throws Exception {
		listWithLanguage(ro(coach("c@x.test")), null, "Whole egg")
			.andExpect(jsonPath("$.items[0].name").value("Ou întreg"));
	}

	@Test
	void copyFollowsAcceptLanguage() throws Exception {
		AppUser user = coach("c@x.test");
		fixtures.setLocale(user, "en");
		mockMvc
			.perform(post("/api/v1/foods/" + libraryId("Whole egg") + "/copy")
				.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(user))
				.header(HttpHeaders.ACCEPT_LANGUAGE, "ro"))
			.andExpect(status().isCreated())
			.andExpect(jsonPath("$.name").value("Ou întreg"));
	}

	@Test
	void searchIgnoresRomanianDiacritics() throws Exception {
		AppUser user = ro(coach("c@x.test"));
		list(user, "q", "branza de vaci").andExpect(jsonPath("$.items[*].name", hasItem("Brânză de vaci slabă")));
		list(user, "q", "PAINE").andExpect(jsonPath("$.items[*].name", hasItem("Pâine albă")));
		list(user, "q", "pâine").andExpect(jsonPath("$.items[*].name", hasItem("Pâine albă")));
		list(user, "q", "creveti").andExpect(jsonPath("$.items[*].name", hasItem("Creveți, cruzi")));
		list(user, "q", "castraveti murati").andExpect(jsonPath("$.items[*].name", hasItem("Castraveți murați")));
	}

	@Test
	void clientLibraryScope() throws Exception {
		list(client("k@x.test"), "scope", "LIBRARY", "q", "Whole egg").andExpect(status().isOk())
			.andExpect(jsonPath("$.items", hasSize(1)))
			.andExpect(jsonPath("$.items[0].owner").value("LIBRARY"));
	}

	@Test
	void coachLibraryScopeWithClientId() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("k@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		list(coach, "clientId", client.getId().toString(), "scope", "LIBRARY", "q", "Whole egg")
			.andExpect(status().isOk())
			.andExpect(jsonPath("$.items", hasSize(1)));
	}

	@Test
	void unlinkedClientIdWithLibraryScopeNotFound() throws Exception {
		AppUser client = client("k@x.test");
		list(coach("c@x.test"), "clientId", client.getId().toString(), "scope", "LIBRARY")
			.andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("CLIENT_NOT_FOUND"));
	}

	@Test
	void searchMatchesEitherLanguage() throws Exception {
		list(ro(coach("c@x.test")), "q", "chicken breast, raw")
			.andExpect(jsonPath("$.items[0].name").value("Piept de pui, crud"));
		list(coach("d@x.test"), "q", "piept de pui, crud")
			.andExpect(jsonPath("$.items[0].name").value("Chicken breast, raw"));
	}

	@Test
	void orderWithoutSearchPutsOwnFirstThenLibraryByName() throws Exception {
		AppUser coach = coach("c@x.test");
		food(coach, "Zebra bar");
		food(coach, "Alpha bar");
		String first = jdbc.queryForObject(
				"SELECT name FROM food WHERE source = 'SYSTEM' ORDER BY lower(name), id LIMIT 1", String.class);
		list(coach).andExpect(status().isOk())
			.andExpect(jsonPath("$.items[0].name").value("Alpha bar"))
			.andExpect(jsonPath("$.items[1].name").value("Zebra bar"))
			.andExpect(jsonPath("$.items[2].name").value(first));
	}

	@Test
	void orderWithSearchByDisplayName() throws Exception {
		MvcResult result = list(ro(coach("c@x.test")), "q", "ou", "size", "100").andExpect(status().isOk())
			.andReturn();
		List<?> items = (List<?>) json.readValue(result.getResponse().getContentAsString(), Map.class).get("items");
		List<String> names = new ArrayList<>();
		for (Object item : items) {
			names.add((String) ((Map<?, ?>) item).get("name"));
		}
		List<String> sorted = new ArrayList<>(names);
		sorted.sort(String.CASE_INSENSITIVE_ORDER);
		assertEquals(sorted, names);
		assertEquals(true, names.size() > 1);
	}

	@Test
	void libraryFoodCannotBeUpdatedOrDeleted() throws Exception {
		AppUser coach = coach("c@x.test");
		UUID id = libraryId("Whole egg");
		mockMvc
			.perform(put("/api/v1/foods/" + id).header(HttpHeaders.AUTHORIZATION, fixtures.bearer(coach))
				.contentType(MediaType.APPLICATION_JSON)
				.content("{\"name\":\"X\",\"kcal100g\":1,\"protein100g\":1,\"carbs100g\":1,\"fat100g\":1}"))
			.andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("FOOD_NOT_FOUND"));
		mockMvc.perform(delete("/api/v1/foods/" + id).header(HttpHeaders.AUTHORIZATION, fixtures.bearer(coach)))
			.andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("FOOD_NOT_FOUND"));
		assertEquals("Whole egg", jdbc.queryForObject("SELECT name FROM food WHERE id = ?", String.class, id));
		assertEquals(1, jdbc.queryForObject("SELECT count(*) FROM food WHERE id = ? AND deleted_at IS NULL",
				Integer.class, id));
	}

	@Test
	void coachCopiesLibraryFood() throws Exception {
		AppUser coach = ro(coach("c@x.test"));
		MvcResult result = copy(coach, libraryId("Whole egg")).andExpect(status().isCreated())
			.andExpect(jsonPath("$.owner").value("OWN"))
			.andExpect(jsonPath("$.name").value("Ou întreg"))
			.andExpect(jsonPath("$.portionName").value("ou"))
			.andExpect(jsonPath("$.portionG").value(50.0))
			.andReturn();
		String id = (String) json.readValue(result.getResponse().getContentAsString(), Map.class).get("id");
		assertEquals("COACH", jdbc.queryForObject("SELECT source FROM food WHERE id = ?::uuid", String.class, id));
		assertEquals(coach.getId(),
				jdbc.queryForObject("SELECT owner_id FROM food WHERE id = ?::uuid", UUID.class, id));
	}

	@Test
	void clientCopiesLibraryFood() throws Exception {
		MvcResult result = copy(client("k@x.test"), libraryId("Whole egg")).andExpect(status().isCreated())
			.andExpect(jsonPath("$.name").value("Whole egg"))
			.andReturn();
		String id = (String) json.readValue(result.getResponse().getContentAsString(), Map.class).get("id");
		assertEquals("CLIENT", jdbc.queryForObject("SELECT source FROM food WHERE id = ?::uuid", String.class, id));
	}

	@Test
	void copyIsIndependent() throws Exception {
		AppUser coach = coach("c@x.test");
		UUID libId = libraryId("Whole egg");
		BigDecimal before = jdbc.queryForObject("SELECT kcal_100g FROM food WHERE id = ?", BigDecimal.class, libId);
		MvcResult result = copy(coach, libId).andExpect(status().isCreated()).andReturn();
		String id = (String) json.readValue(result.getResponse().getContentAsString(), Map.class).get("id");
		mockMvc
			.perform(put("/api/v1/foods/" + id).header(HttpHeaders.AUTHORIZATION, fixtures.bearer(coach))
				.contentType(MediaType.APPLICATION_JSON)
				.content("{\"name\":\"Mine\",\"kcal100g\":1,\"protein100g\":1,\"carbs100g\":1,\"fat100g\":1}"))
			.andExpect(status().isOk());
		assertEquals(0, before
			.compareTo(jdbc.queryForObject("SELECT kcal_100g FROM food WHERE id = ?", BigDecimal.class, libId)));
	}

	@Test
	void copyOfNonLibraryFoodNotFound() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("k@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		for (Object id : List.of(food(coach, "Mine").getId(), food(client, "Theirs").getId(), UUID.randomUUID())) {
			copy(coach, id).andExpect(status().isNotFound()).andExpect(jsonPath("$.code").value("FOOD_NOT_FOUND"));
		}
	}

	@Test
	void adminCannotCopy() throws Exception {
		AppUser admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "ad@x.test");
		copy(admin, libraryId("Whole egg")).andExpect(status().isForbidden());
		mockMvc.perform(post("/api/v1/foods/" + libraryId("Whole egg") + "/copy")).andExpect(status().isUnauthorized());
	}

}
