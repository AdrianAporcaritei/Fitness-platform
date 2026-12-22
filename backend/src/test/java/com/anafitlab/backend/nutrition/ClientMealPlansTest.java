package com.anafitlab.backend.nutrition;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.atomic.AtomicReference;

import javax.sql.DataSource;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.mock.web.MockHttpServletResponse;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.auth.repository.AppUserRepository;
import com.anafitlab.backend.client.entity.CoachClient;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.nutrition.entity.Food;
import com.anafitlab.backend.nutrition.entity.FoodSource;
import com.anafitlab.backend.nutrition.repository.FoodRepository;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.MutableClock;
import com.anafitlab.backend.support.NotificationRows;
import com.anafitlab.backend.support.RowLockRace;
import com.anafitlab.backend.support.TestFixtures;

import tools.jackson.databind.ObjectMapper;

class ClientMealPlansTest extends IntegrationTestBase {

	/** The client (Europe/Bucharest) is on 2026-11-10 at this instant. */
	private static final Instant NOW = Instant.parse("2026-11-10T09:00:00Z");

	@Autowired
	MockMvc mockMvc;

	@Autowired
	NotificationRows notifications;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	FoodRepository foods;

	@Autowired
	AppUserRepository users;

	@Autowired
	JdbcTemplate jdbc;

	@Autowired
	ObjectMapper json;

	@Autowired
	DataSource dataSource;

	@Autowired
	MutableClock clock;

	private AppUser coach;

	private AppUser client;

	@BeforeEach
	void setUp() {
		clock.set(NOW);
		coach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach@x.test");
		client = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "client@x.test");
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
		f.setPortionName("slice");
		f.setPortionG(new BigDecimal("30"));
		return foods.saveAndFlush(f);
	}

	private String template(AppUser owner, int cycleDays) throws Exception {
		String response = mockMvc
			.perform(auth(post("/api/v1/meal-plans"), owner).contentType(MediaType.APPLICATION_JSON)
				.content("{\"name\":\"Cut\",\"description\":\"Lean\",\"cycleDays\":" + cycleDays + "}"))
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

	private static String portions(Object foodId, String n) {
		return "{\"kind\":\"FOOD\",\"foodId\":\"" + foodId + "\",\"portionCount\":" + n + "}";
	}

	private static String recipeItem(Object recipeId, String servings) {
		return "{\"kind\":\"RECIPE\",\"recipeId\":\"" + recipeId + "\",\"servings\":" + servings + "}";
	}

	private String recipe(AppUser owner, Food a, Food b) throws Exception {
		String body = "{\"title\":\"Porridge\",\"servings\":2,\"visibility\":\"PRIVATE\",\"ingredients\":["
				+ "{\"foodId\":\"" + a.getId() + "\",\"quantityG\":80},{\"foodId\":\"" + b.getId()
				+ "\",\"quantityG\":200}]}";
		String response = mockMvc
			.perform(auth(post("/api/v1/recipes"), owner).contentType(MediaType.APPLICATION_JSON).content(body))
			.andExpect(status().isCreated())
			.andReturn()
			.getResponse()
			.getContentAsString();
		return json.readTree(response).get("id").asString();
	}

	private ResultActions assign(AppUser actor, String templateId, AppUser forClient, String start, int length)
			throws Exception {
		return assignBody(actor, templateId, "{\"clientId\":\"" + forClient.getId() + "\",\"startDate\":\"" + start
				+ "\",\"lengthDays\":" + length + "}");
	}

	private ResultActions assignBody(AppUser actor, String templateId, String body) throws Exception {
		return mockMvc.perform(auth(post("/api/v1/meal-plans/" + templateId + "/assign"), actor)
			.contentType(MediaType.APPLICATION_JSON)
			.content(body));
	}

	private String assigned(AppUser actor, String templateId, AppUser forClient, String start, int length)
			throws Exception {
		String response = assign(actor, templateId, forClient, start, length).andExpect(status().isCreated())
			.andReturn()
			.getResponse()
			.getContentAsString();
		return json.readTree(response).get("id").asString();
	}

	private ResultActions list(AppUser actor, AppUser forClient) throws Exception {
		return mockMvc.perform(auth(get("/api/v1/clients/" + forClient.getId() + "/meal-plans"), actor));
	}

	private static void assertFieldCode(ResultActions result, String field, String code) throws Exception {
		result.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("VALIDATION_FAILED"))
			.andExpect(jsonPath("$.errors[?(@.field=='" + field + "')].code").value(hasItem(code)));
	}

	private static void assertCode(ResultActions result, int status, String code) throws Exception {
		result.andExpect(status().is(status)).andExpect(jsonPath("$.code").value(code));
	}

	/** Notes and summed item values of each day of a plan, by day index. */
	private List<Map<String, Object>> dayContent(String planId) {
		return jdbc.queryForList("""
				SELECT d.day_index, d.notes, count(i.id) AS items, coalesce(sum(i.kcal), 0) AS kcal,
				       coalesce(sum(i.protein_g), 0) AS protein, string_agg(i.food_id::text, ',' ORDER BY i.position) AS foods
				FROM meal_plan_day d
				LEFT JOIN meal m ON m.meal_plan_day_id = d.id
				LEFT JOIN meal_item i ON i.meal_id = m.id
				WHERE d.meal_plan_id = ?::uuid
				GROUP BY d.day_index, d.notes
				ORDER BY d.day_index""", planId);
	}

	private List<UUID> itemIds(String planId, int dayIndex) {
		return jdbc.queryForList("""
				SELECT i.id FROM meal_item i JOIN meal m ON m.id = i.meal_id JOIN meal_plan_day d ON d.id = m.meal_plan_day_id
				WHERE d.meal_plan_id = ?::uuid AND d.day_index = ? ORDER BY i.position""", UUID.class, planId,
				dayIndex);
	}

	// ---- assign

	@Test
	void assignCreatesDatedCopy() throws Exception {
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String t = template(coach, 3);

		assign(coach, t, client, "2026-11-12", 10).andExpect(status().isCreated())
			.andExpect(jsonPath("$.id").isNotEmpty())
			.andExpect(jsonPath("$.name").value("Cut"))
			.andExpect(jsonPath("$.templateId").value(t))
			.andExpect(jsonPath("$.cycleDays").value(3))
			.andExpect(jsonPath("$.startDate").value("2026-11-12"))
			.andExpect(jsonPath("$.endDate").value("2026-11-21"))
			.andExpect(jsonPath("$.lengthDays").value(10))
			.andExpect(jsonPath("$.status").value("ACTIVE"))
			.andExpect(jsonPath("$.endedAt").value(nullValue()))
			.andExpect(jsonPath("$.createdAt").isNotEmpty());

		list(coach, client).andExpect(status().isOk())
			.andExpect(jsonPath("$", hasSize(1)))
			.andExpect(jsonPath("$[0].templateId").value(t))
			.andExpect(jsonPath("$[0].endDate").value("2026-11-21"));
		Map<String, Object> row = jdbc.queryForMap(
				"SELECT coach_id, client_id, description, cycle_days FROM meal_plan WHERE client_id IS NOT NULL");
		assertThat(row.get("coach_id")).isEqualTo(coach.getId());
		assertThat(row.get("client_id")).isEqualTo(client.getId());
		assertThat(row.get("description")).isEqualTo("Lean");
	}

	@Test
	void assignStartingTodayIsAllowed() throws Exception {
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		assign(coach, template(coach, 1), client, "2026-11-10", 1).andExpect(status().isCreated())
			.andExpect(jsonPath("$.endDate").value("2026-11-10"));
	}

	@Test
	void assignRepeatsCycle() throws Exception {
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		Food a = food(coach, "A", "100.0");
		Food b = food(coach, "B", "250.0");
		String t = template(coach, 7);
		for (int i = 0; i < 7; i++) {
			saveDay(coach, t, i, "Day " + i, grams(i % 2 == 0 ? a.getId() : b.getId(), String.valueOf(100 + 10 * i)));
		}

		String copy = assigned(coach, t, client, "2026-11-12", 10);

		List<Map<String, Object>> template = dayContent(t);
		List<Map<String, Object>> days = dayContent(copy);
		assertThat(days).hasSize(10);
		for (int d = 0; d < 10; d++) {
			Map<String, Object> expected = new HashMap<>(template.get(d % 7));
			expected.put("day_index", d);
			assertThat(days.get(d)).as("day %d", d).isEqualTo(expected);
		}
		assertThat(days.get(7).get("notes")).isEqualTo("Day 0");
		assertThat(days.get(9).get("notes")).isEqualTo("Day 2");
		// Rows are new: neither shared with the template nor between repetitions of the cycle.
		assertThat(itemIds(copy, 7)).doesNotContainAnyElementsOf(itemIds(t, 0))
			.doesNotContainAnyElementsOf(itemIds(copy, 0));
		assertThat(itemIds(copy, 9)).doesNotContainAnyElementsOf(itemIds(t, 2))
			.doesNotContainAnyElementsOf(itemIds(copy, 2));
	}

	@Test
	void assignMarksPlannedValues() throws Exception {
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		Food a = food(coach, "A", "100.0");
		Food b = food(coach, "B", "250.0");
		String r = recipe(coach, a, b);
		String t = template(coach, 1);
		saveDay(coach, t, 0, null, grams(a.getId(), "150"), portions(b.getId(), "2"), recipeItem(r, "1.5"));

		String copy = assigned(coach, t, client, "2026-11-12", 2);

		String items = """
				FROM meal_item i JOIN meal m ON m.id = i.meal_id JOIN meal_plan_day d ON d.id = m.meal_plan_day_id
				WHERE d.meal_plan_id = ?::uuid""";
		assertThat(jdbc.queryForObject("SELECT count(*) " + items, Integer.class, copy)).isEqualTo(6);
		assertThat(jdbc.queryForObject("SELECT count(*) " + items + " " + """
				 AND i.original_quantity_g IS NOT DISTINCT FROM i.quantity_g
				 AND i.original_portion_count IS NOT DISTINCT FROM i.portion_count
				 AND i.original_servings IS NOT DISTINCT FROM i.servings
				 AND NOT i.added_by_client AND NOT i.is_removed AND i.modified_by IS NULL AND i.modified_at IS NULL
				 AND (i.original_quantity_g IS NOT NULL OR i.original_servings IS NOT NULL)""", Integer.class, copy))
			.isEqualTo(6);
		assertThat(jdbc.queryForObject("SELECT count(*) FROM meal_item i WHERE i.original_portion_count = 2"
				+ " AND i.meal_id IN (SELECT m.id FROM meal m JOIN meal_plan_day d ON d.id = m.meal_plan_day_id"
				+ " WHERE d.meal_plan_id = ?::uuid)", Integer.class, copy)).isEqualTo(2);

		String ingredients = """
				FROM meal_item_ingredient g JOIN meal_item i ON i.id = g.meal_item_id JOIN meal m ON m.id = i.meal_id
				JOIN meal_plan_day d ON d.id = m.meal_plan_day_id WHERE d.meal_plan_id = ?::uuid""";
		assertThat(jdbc.queryForObject("SELECT count(*) " + ingredients, Integer.class, copy)).isEqualTo(4);
		assertThat(jdbc.queryForObject("SELECT count(*) " + ingredients + " " + """
				 AND g.original_quantity_g = g.quantity_g AND NOT g.added_by_client AND NOT g.is_removed
				 AND g.modified_by IS NULL AND g.modified_at IS NULL""", Integer.class, copy)).isEqualTo(4);
		// The template itself stays without planned values.
		assertThat(jdbc.queryForObject("SELECT count(*) " + items + " AND (i.original_quantity_g IS NOT NULL"
				+ " OR i.original_servings IS NOT NULL)", Integer.class, t)).isZero();
	}

	@Test
	void assignCopiesDeletedFoodAndRecipe() throws Exception {
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		Food a = food(coach, "A", "100.0");
		Food b = food(coach, "B", "250.0");
		String r = recipe(coach, a, b);
		String t = template(coach, 1);
		saveDay(coach, t, 0, null, grams(a.getId(), "150"), recipeItem(r, "1"));
		mockMvc.perform(auth(delete("/api/v1/foods/" + a.getId()), coach)).andExpect(status().isNoContent());
		mockMvc.perform(auth(delete("/api/v1/recipes/" + r), coach)).andExpect(status().isNoContent());

		String copy = assigned(coach, t, client, "2026-11-12", 1);

		Map<String, Object> expected = new HashMap<>(dayContent(t).get(0));
		assertThat(dayContent(copy)).containsExactly(expected);
		assertThat(jdbc.queryForObject("""
				SELECT count(*) FROM meal_item i JOIN meal m ON m.id = i.meal_id JOIN meal_plan_day d ON d.id = m.meal_plan_day_id
				WHERE d.meal_plan_id = ?::uuid AND i.recipe_id = ?::uuid""", Integer.class, copy, r)).isEqualTo(1);
	}

	@Test
	void inPastUsesClientTimezone() throws Exception {
		client.setTimezone("Pacific/Auckland");
		users.save(client);
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String t = template(coach, 1);
		// 12:00 UTC on the 17th is already 01:00 on the 18th in Auckland.
		clock.set(Instant.parse("2026-11-17T12:00:00Z"));

		assertFieldCode(assign(coach, t, client, "2026-11-17", 3), "startDate", "IN_PAST");
		assign(coach, t, client, "2026-11-18", 3).andExpect(status().isCreated());
	}

	@Test
	void lengthOutOfRange() throws Exception {
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String t = template(coach, 1);

		assertFieldCode(assign(coach, t, client, "2026-11-12", 0), "lengthDays", "OUT_OF_RANGE");
		assertFieldCode(assign(coach, t, client, "2026-11-12", 91), "lengthDays", "OUT_OF_RANGE");
		assign(coach, t, client, "2026-11-12", 90).andExpect(status().isCreated())
			.andExpect(jsonPath("$.endDate").value("2027-02-09"));

		ResultActions missing = assignBody(coach, t, "{}");
		assertFieldCode(missing, "clientId", "REQUIRED");
		assertFieldCode(missing, "startDate", "REQUIRED");
		assertFieldCode(missing, "lengthDays", "REQUIRED");
	}

	@Test
	void overlapRules() throws Exception {
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String t = template(coach, 1);
		String first = assigned(coach, t, client, "2026-11-20", 10); // 20th ... 29th

		assertCode(assign(coach, t, client, "2026-11-25", 6), 409, "MEAL_PLAN_OVERLAP");
		assertCode(assign(coach, t, client, "2026-11-12", 9), 409, "MEAL_PLAN_OVERLAP"); // 12th ... 20th
		assertCode(assign(coach, t, client, "2026-11-21", 2), 409, "MEAL_PLAN_OVERLAP"); // inside
		assertCode(assign(coach, t, client, "2026-11-15", 20), 409, "MEAL_PLAN_OVERLAP"); // around
		assign(coach, t, client, "2026-11-30", 6).andExpect(status().isCreated()); // touches the end
		assign(coach, t, client, "2026-11-15", 5).andExpect(status().isCreated()); // 15th ... 19th, touches the start

		// An ENDED plan counts with its shortened range: 20th ... 22nd.
		jdbc.update("UPDATE meal_plan SET status = 'ENDED', ended_at = now(), length_days = 3 WHERE id = ?::uuid",
				first);
		assertCode(assign(coach, t, client, "2026-11-22", 1), 409, "MEAL_PLAN_OVERLAP");
		assign(coach, t, client, "2026-11-23", 7).andExpect(status().isCreated()); // 23rd ... 29th
		assertThat(jdbc.queryForObject("SELECT count(*) FROM meal_plan WHERE client_id IS NOT NULL", Integer.class))
			.isEqualTo(4);
	}

	@Test
	void overlapWithPreviousCoachPlanBlocks() throws Exception {
		CoachClient oldLink = fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		assigned(coach, template(coach, 1), client, "2026-11-20", 10);
		jdbc.update("UPDATE coach_client SET status = 'ENDED', ended_at = now() WHERE id = ?", oldLink.getId());
		AppUser next = fixtures.user(Role.COACH, UserStatus.ACTIVE, "next@x.test");
		fixtures.link(next, client, RelationshipStatus.ACTIVE);
		String t = template(next, 1);

		assertCode(assign(next, t, client, "2026-11-29", 3), 409, "MEAL_PLAN_OVERLAP");
		assign(next, t, client, "2026-11-30", 3).andExpect(status().isCreated());
	}

	@Test
	void templateEditsDoNotReachCopy() throws Exception {
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		Food a = food(coach, "A", "100.0");
		Food b = food(coach, "B", "250.0");
		String t = template(coach, 3);
		saveDay(coach, t, 0, "Zero", grams(a.getId(), "100"));
		saveDay(coach, t, 1, "One", grams(b.getId(), "200"));
		saveDay(coach, t, 2, "Two", grams(a.getId(), "300"), grams(b.getId(), "50"));
		String copy = assigned(coach, t, client, "2026-11-12", 3);
		List<Map<String, Object>> before = dayContent(copy);

		saveDay(coach, t, 0, "Changed", grams(b.getId(), "999"));
		mockMvc.perform(auth(delete("/api/v1/meal-plans/" + t + "/days/1"), coach)).andExpect(status().isOk());
		assertThat(dayContent(copy)).isEqualTo(before);
		list(coach, client).andExpect(jsonPath("$[0].templateId").value(t));

		mockMvc.perform(auth(delete("/api/v1/meal-plans/" + t), coach)).andExpect(status().isNoContent());
		assertThat(dayContent(copy)).isEqualTo(before);
		list(coach, client).andExpect(jsonPath("$[0].templateId").value(nullValue()))
			.andExpect(jsonPath("$[0].cycleDays").value(3))
			.andExpect(jsonPath("$[0].lengthDays").value(3));
	}

	// ---- access

	@Test
	void accessRules() throws Exception {
		AppUser other = fixtures.user(Role.COACH, UserStatus.ACTIVE, "other@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String t = template(coach, 1);

		// Another coach's template, even with an ACTIVE link of their own.
		AppUser otherClient = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "oc@x.test");
		fixtures.link(other, otherClient, RelationshipStatus.ACTIVE);
		assertCode(assign(other, t, otherClient, "2026-11-12", 1), 404, "MEAL_PLAN_NOT_FOUND");
		assertCode(assign(coach, UUID.randomUUID().toString(), client, "2026-11-12", 1), 404, "MEAL_PLAN_NOT_FOUND");

		// No link, a PAUSED link, an ENDED link.
		assertCode(assign(coach, t, otherClient, "2026-11-12", 1), 404, "CLIENT_NOT_FOUND");
		AppUser paused = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "p@x.test");
		fixtures.link(coach, paused, RelationshipStatus.PAUSED);
		assertCode(assign(coach, t, paused, "2026-11-12", 1), 404, "CLIENT_NOT_FOUND");
		AppUser ended = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "e@x.test");
		fixtures.link(coach, ended, RelationshipStatus.ENDED);
		assertCode(assign(coach, t, ended, "2026-11-12", 1), 404, "CLIENT_NOT_FOUND");

		// Assigning is coach only.
		assign(client, t, client, "2026-11-12", 1).andExpect(status().isForbidden());
		assertThat(jdbc.queryForObject("SELECT count(*) FROM meal_plan WHERE client_id IS NOT NULL", Integer.class))
			.isZero();
	}

	@Test
	void listAccessRules() throws Exception {
		CoachClient link = fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String t = template(coach, 1);
		String id = assigned(coach, t, client, "2026-11-12", 2);

		list(client, client).andExpect(status().isOk()).andExpect(jsonPath("$[*].id", contains(id)));
		jdbc.update("UPDATE coach_client SET status = 'PAUSED' WHERE id = ?", link.getId());
		list(coach, client).andExpect(status().isOk()).andExpect(jsonPath("$[*].id", contains(id)));

		AppUser stranger = fixtures.user(Role.COACH, UserStatus.ACTIVE, "s@x.test");
		assertCode(list(stranger, client), 404, "CLIENT_NOT_FOUND");
		AppUser otherClient = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "oc@x.test");
		assertCode(list(otherClient, client), 404, "CLIENT_NOT_FOUND");
		AppUser admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "a@x.test");
		list(admin, client).andExpect(status().isForbidden());
	}

	@Test
	void listShowsCoachOnlyTheirOwnPlansNewestFirst() throws Exception {
		CoachClient oldLink = fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String old = assigned(coach, template(coach, 1), client, "2026-11-12", 3);
		jdbc.update("UPDATE coach_client SET status = 'ENDED', ended_at = now() WHERE id = ?", oldLink.getId());
		AppUser next = fixtures.user(Role.COACH, UserStatus.ACTIVE, "next@x.test");
		fixtures.link(next, client, RelationshipStatus.ACTIVE);
		String t = template(next, 1);
		String early = assigned(next, t, client, "2026-11-20", 2);
		String late = assigned(next, t, client, "2026-12-01", 2);

		list(next, client).andExpect(status().isOk()).andExpect(jsonPath("$[*].id", contains(late, early)));
		list(client, client).andExpect(status().isOk()).andExpect(jsonPath("$[*].id", contains(late, early, old)));
	}

	// ---- end and delete

	private ResultActions end(AppUser actor, AppUser forClient, String planId) throws Exception {
		return mockMvc.perform(auth(post("/api/v1/clients/" + forClient.getId() + "/meal-plans/" + planId + "/end"), actor));
	}

	private ResultActions deletePlan(AppUser actor, AppUser forClient, String planId) throws Exception {
		return mockMvc.perform(auth(delete("/api/v1/clients/" + forClient.getId() + "/meal-plans/" + planId), actor));
	}

	private List<Integer> dayIndexes(String planId) {
		return jdbc.queryForList("SELECT day_index FROM meal_plan_day WHERE meal_plan_id = ?::uuid ORDER BY day_index",
				Integer.class, planId);
	}

	/** Assigns from 2026-11-12 and moves the clock so the client's today is 2026-11-15 (started 3 days ago). */
	private String startedPlan() throws Exception {
		String id = assigned(coach, template(coach, 2), client, "2026-11-12", 10);
		clock.set(Instant.parse("2026-11-15T09:00:00Z"));
		return id;
	}

	@Test
	void endShortensToToday() throws Exception {
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String id = startedPlan();

		end(coach, client, id).andExpect(status().isOk())
			.andExpect(jsonPath("$.id").value(id))
			.andExpect(jsonPath("$.status").value("ENDED"))
			.andExpect(jsonPath("$.endedAt").isNotEmpty())
			.andExpect(jsonPath("$.lengthDays").value(4))
			.andExpect(jsonPath("$.endDate").value("2026-11-15"));

		assertThat(dayIndexes(id)).containsExactly(0, 1, 2, 3);
		mockMvc
			.perform(auth(get("/api/v1/clients/" + client.getId() + "/meal-days?from=2026-11-12&to=2026-11-25"),
					coach))
			.andExpect(status().isOk())
			.andExpect(jsonPath("$.days", hasSize(4)))
			.andExpect(jsonPath("$.days[3].date").value("2026-11-15"));
	}

	@Test
	void endUsesClientToday() throws Exception {
		client.setTimezone("Pacific/Auckland");
		users.save(client);
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String id = assigned(coach, template(coach, 1), client, "2026-11-17", 10);
		// 12:00 UTC on the 17th is already the 18th in Auckland, so day indexes 0 and 1 stay.
		clock.set(Instant.parse("2026-11-17T12:00:00Z"));

		end(coach, client, id).andExpect(status().isOk()).andExpect(jsonPath("$.lengthDays").value(2));
		assertThat(dayIndexes(id)).containsExactly(0, 1);
	}

	@Test
	void endAfterLastDayKeepsLength() throws Exception {
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String id = assigned(coach, template(coach, 1), client, "2026-11-10", 5);
		clock.set(Instant.parse("2026-11-20T09:00:00Z"));

		end(coach, client, id).andExpect(status().isOk())
			.andExpect(jsonPath("$.status").value("ENDED"))
			.andExpect(jsonPath("$.lengthDays").value(5))
			.andExpect(jsonPath("$.endDate").value("2026-11-14"));
		assertThat(dayIndexes(id)).containsExactly(0, 1, 2, 3, 4);
	}

	@Test
	void endLongFinishedPlanIsNot500() throws Exception {
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String id = assigned(coach, template(coach, 1), client, "2026-11-10", 30);
		clock.set(Instant.parse("2027-02-18T09:00:00Z"));

		end(coach, client, id).andExpect(status().isOk()).andExpect(jsonPath("$.lengthDays").value(30));
	}

	@Test
	void endOnStartDay() throws Exception {
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String id = assigned(coach, template(coach, 1), client, "2026-11-10", 5);

		end(coach, client, id).andExpect(status().isOk()).andExpect(jsonPath("$.lengthDays").value(1));
		assertThat(dayIndexes(id)).containsExactly(0);
	}

	@Test
	void endBeforeStart409() throws Exception {
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String id = assigned(coach, template(coach, 1), client, "2026-11-11", 5);

		assertCode(end(coach, client, id), 409, "PLAN_NOT_STARTED");
		assertThat(dayIndexes(id)).hasSize(5);
	}

	@Test
	void endTwice409() throws Exception {
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String id = startedPlan();

		end(coach, client, id).andExpect(status().isOk());
		assertCode(end(coach, client, id), 409, "PLAN_ENDED");
	}

	@Test
	void deleteBeforeStart() throws Exception {
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String id = assigned(coach, template(coach, 2), client, "2026-11-11", 4);

		deletePlan(coach, client, id).andExpect(status().isNoContent());
		assertThat(jdbc.queryForObject("SELECT count(*) FROM meal_plan WHERE id = ?::uuid", Integer.class, id)).isZero();
		assertThat(jdbc.queryForObject("SELECT count(*) FROM meal_plan_day WHERE meal_plan_id = ?::uuid",
				Integer.class, id))
			.isZero();
		list(coach, client).andExpect(jsonPath("$", hasSize(0)));
	}

	@Test
	void deleteAfterStart409() throws Exception {
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String id = assigned(coach, template(coach, 1), client, "2026-11-10", 4);

		assertCode(deletePlan(coach, client, id), 409, "PLAN_STARTED");
		assertThat(dayIndexes(id)).hasSize(4);
	}

	@Test
	void endAndDeleteAccess() throws Exception {
		CoachClient link = fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String id = assigned(coach, template(coach, 1), client, "2026-11-10", 4);
		String future = assigned(coach, template(coach, 1), client, "2026-12-10", 4);

		// A client may not end or delete.
		end(client, client, id).andExpect(status().isForbidden());
		deletePlan(client, client, future).andExpect(status().isForbidden());
		AppUser admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "a@x.test");
		end(admin, client, id).andExpect(status().isForbidden());

		// A plan id of another client.
		AppUser otherClient = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "oc@x.test");
		fixtures.link(coach, otherClient, RelationshipStatus.ACTIVE);
		assertCode(end(coach, otherClient, id), 404, "MEAL_PLAN_NOT_FOUND");
		assertCode(deletePlan(coach, otherClient, future), 404, "MEAL_PLAN_NOT_FOUND");
		assertCode(end(coach, client, UUID.randomUUID().toString()), 404, "MEAL_PLAN_NOT_FOUND");
		// A template id is not a client plan.
		assertCode(deletePlan(coach, client, template(coach, 1)), 404, "MEAL_PLAN_NOT_FOUND");

		// A PAUSED link is read-only.
		jdbc.update("UPDATE coach_client SET status = 'PAUSED' WHERE id = ?", link.getId());
		assertCode(end(coach, client, id), 404, "CLIENT_NOT_FOUND");
		assertCode(deletePlan(coach, client, future), 404, "CLIENT_NOT_FOUND");
		assertThat(dayIndexes(id)).hasSize(4);
	}

	@Test
	void previousCoachPlanNotFoundForNewCoach() throws Exception {
		CoachClient oldLink = fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String old = assigned(coach, template(coach, 1), client, "2026-11-10", 4);
		String oldFuture = assigned(coach, template(coach, 1), client, "2026-12-10", 4);
		jdbc.update("UPDATE coach_client SET status = 'ENDED', ended_at = now() WHERE id = ?", oldLink.getId());
		AppUser next = fixtures.user(Role.COACH, UserStatus.ACTIVE, "next@x.test");
		fixtures.link(next, client, RelationshipStatus.ACTIVE);

		assertCode(end(next, client, old), 404, "MEAL_PLAN_NOT_FOUND");
		assertCode(deletePlan(next, client, oldFuture), 404, "MEAL_PLAN_NOT_FOUND");
		assertThat(dayIndexes(old)).hasSize(4);
	}

	@Test
	void endedPlanFreesLaterDates() throws Exception {
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String id = startedPlan();
		String t = template(coach, 1);
		assertCode(assign(coach, t, client, "2026-11-16", 3), 409, "MEAL_PLAN_OVERLAP");

		end(coach, client, id).andExpect(status().isOk());
		assign(coach, t, client, "2026-11-16", 3).andExpect(status().isCreated());
	}

	// ---- concurrency

	@Test
	void concurrentAssignsDoNotOverlap() throws Exception {
		CoachClient link = fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String t = template(coach, 1);
		AtomicReference<MockHttpServletResponse> response = new AtomicReference<>();

		Throwable outcome = RowLockRace.run(dataSource, "SELECT 1 FROM coach_client WHERE id = ? FOR UPDATE", """
				INSERT INTO meal_plan (coach_id, name, cycle_days, client_id, start_date, length_days, status)
				SELECT coach_id, 'Other', 1, client_id, DATE '2026-11-20', 5, 'ACTIVE' FROM coach_client WHERE id = ?""",
				link.getId(), () -> {
					try {
						response.set(assign(coach, t, client, "2026-11-22", 3).andReturn().getResponse());
					}
					catch (Exception e) {
						throw new IllegalStateException(e);
					}
				});

		assertThat(outcome).isNull();
		assertThat(response.get().getStatus()).isEqualTo(409);
		assertThat(response.get().getContentAsString()).contains("MEAL_PLAN_OVERLAP");
		assertThat(jdbc.queryForObject("SELECT count(*) FROM meal_plan WHERE client_id IS NOT NULL", Integer.class))
			.isEqualTo(1);
	}

	// ---- notifications

	@Test
	void assignNotifiesClient() throws Exception {
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);

		String planId = assigned(coach, template(coach, 1), client, "2026-11-12", 3);

		assertThat(notifications.forUser(client.getId())).singleElement().satisfies(row -> {
			assertThat(row.get("type")).isEqualTo("MEAL_PLAN_ASSIGNED");
			assertThat(row.get("related_user_id")).isEqualTo(coach.getId());
			assertThat(row.get("payload"))
				.isEqualTo(Map.of("planId", planId, "planName", "Cut", "startDate", "2026-11-12"));
		});
		assertThat(notifications.forUser(coach.getId())).isEmpty();
	}

}
