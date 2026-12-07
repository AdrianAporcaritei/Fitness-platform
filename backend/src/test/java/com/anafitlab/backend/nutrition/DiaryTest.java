package com.anafitlab.backend.nutrition;

import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.empty;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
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

/** The diary read endpoints: one day and a range. */
class DiaryTest extends IntegrationTestBase {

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

	private ResultActions day(AppUser actor, String date) throws Exception {
		return mockMvc.perform(auth(get("/api/v1/clients/" + client.getId() + "/diary/" + date), actor));
	}

	private ResultActions range(AppUser actor, String query) throws Exception {
		return mockMvc.perform(auth(get("/api/v1/clients/" + client.getId() + "/diary" + query), actor));
	}

	private static void assertCode(ResultActions result, int status, String code) throws Exception {
		result.andExpect(status().is(status)).andExpect(jsonPath("$.code").value(code));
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

	/** A plan starting 2026-11-18 whose day 0 has one lunch with one item of 150 g (150 kcal); returns the plan id. */
	private String plan(Food f) throws Exception {
		String created = mockMvc
			.perform(auth(post("/api/v1/meal-plans"), coach).contentType(MediaType.APPLICATION_JSON)
				.content("{\"name\":\"Cut\",\"description\":null,\"cycleDays\":1}"))
			.andExpect(status().isCreated())
			.andReturn()
			.getResponse()
			.getContentAsString();
		String template = json.readTree(created).get("id").asString();
		mockMvc
			.perform(auth(put("/api/v1/meal-plans/" + template + "/days/0"), coach)
				.contentType(MediaType.APPLICATION_JSON)
				.content("{\"notes\":null,\"meals\":[{\"mealType\":\"LUNCH\",\"items\":[{\"kind\":\"FOOD\",\"foodId\":\""
						+ f.getId() + "\",\"quantityG\":150}]}]}"))
			.andExpect(status().isOk());
		String assigned = mockMvc
			.perform(auth(post("/api/v1/meal-plans/" + template + "/assign"), coach)
				.contentType(MediaType.APPLICATION_JSON)
				.content("{\"clientId\":\"" + client.getId() + "\",\"startDate\":\"2026-11-18\",\"lengthDays\":3}"))
			.andExpect(status().isCreated())
			.andReturn()
			.getResponse()
			.getContentAsString();
		return json.readTree(assigned).get("id").asString();
	}

	private void tick(String planId, int dayIndex) {
		jdbc.update("""
				UPDATE meal SET eaten_at = '2026-11-18T10:00:00Z' WHERE meal_plan_day_id IN (
				SELECT id FROM meal_plan_day WHERE meal_plan_id = ?::uuid AND day_index = ?)""", planId, dayIndex);
	}

	private UUID diaryRow(String date, String notes) {
		UUID id = UUID.randomUUID();
		jdbc.update("INSERT INTO food_diary (id, client_id, date, notes) VALUES (?, ?, ?::date, ?)", id,
				client.getId(), date, notes);
		return id;
	}

	private void entry(UUID diary, String mealType, int position, String name, String kcal) {
		jdbc.update("""
				INSERT INTO food_diary_entry (diary_id, meal_type, position, kind, name, quantity_g, kcal, protein_g,
				carbs_g, fat_g, fibre_g, logged_at) VALUES (?, ?, ?, 'FOOD', ?, 100.0, ?::numeric, 1.0, 2.0, 3.0, 0.5,
				'2026-11-18T08:00:00Z')""", diary, mealType, position, name, kcal);
	}

	/** Closes the open target the day before, like the real flow does, then adds an open one. */
	private void target(String from, int kcal) {
		jdbc.update("UPDATE nutrition_target SET valid_to = ?::date - 1 WHERE client_id = ? AND valid_to IS NULL", from,
				client.getId());
		jdbc.update("""
				INSERT INTO nutrition_target (client_id, valid_from, kcal, protein_g, carbs_g, fat_g, origin)
				VALUES (?, ?::date, ?, 150.0, 200.5, 60.0, 'CALCULATED')""", client.getId(), from, kcal);
	}

	// ---- day

	@Test
	void clientReadsEmptyDayWithoutPlan() throws Exception {
		day(client, "2026-11-18").andExpect(status().isOk())
			.andExpect(jsonPath("$.date").value("2026-11-18"))
			.andExpect(jsonPath("$.today").value("2026-11-18"))
			.andExpect(jsonPath("$.loggable").value(true))
			.andExpect(jsonPath("$.mealDay").value(nullValue()))
			.andExpect(jsonPath("$.extras", empty()))
			.andExpect(jsonPath("$.notes").value(nullValue()))
			.andExpect(jsonPath("$.target").value(nullValue()))
			.andExpect(jsonPath("$.totals.planned").value(nullValue()))
			.andExpect(jsonPath("$.totals.eaten.kcal").value(0.0))
			.andExpect(jsonPath("$.totals.eaten.proteinG").value(0.0))
			.andExpect(jsonPath("$.totals.eaten.carbsG").value(0.0))
			.andExpect(jsonPath("$.totals.eaten.fatG").value(0.0))
			.andExpect(jsonPath("$.totals.eaten.fibreG").value(0.0));
	}

	@Test
	void planDayCarriesMealDayAndPlanned() throws Exception {
		plan(food(coach, "A", "100.0"));
		day(client, "2026-11-18").andExpect(status().isOk())
			.andExpect(jsonPath("$.mealDay.dayIndex").value(0))
			.andExpect(jsonPath("$.mealDay.meals", hasSize(1)))
			.andExpect(jsonPath("$.totals.planned.kcal").value(150.0))
			.andExpect(jsonPath("$.totals.eaten.kcal").value(0.0));
		// A date past the plan has no plan day.
		day(client, "2026-11-25").andExpect(jsonPath("$.mealDay").value(nullValue()))
			.andExpect(jsonPath("$.totals.planned").value(nullValue()));
	}

	@Test
	void eatenCountsTickedMealsAndExtras() throws Exception {
		String plan = plan(food(coach, "A", "100.0"));
		UUID diary = diaryRow("2026-11-18", "felt good");
		entry(diary, "SNACK", 0, "Apple", "52.0");
		day(client, "2026-11-18").andExpect(jsonPath("$.totals.eaten.kcal").value(52.0))
			.andExpect(jsonPath("$.notes").value("felt good"));
		tick(plan, 0);
		day(client, "2026-11-18").andExpect(jsonPath("$.totals.eaten.kcal").value(202.0))
			.andExpect(jsonPath("$.totals.eaten.proteinG").value(16.0))
			.andExpect(jsonPath("$.totals.planned.kcal").value(150.0))
			.andExpect(jsonPath("$.mealDay.meals[0].eatenAt").value("2026-11-18T10:00:00Z"));
		// A removed item no longer counts as eaten.
		jdbc.update("UPDATE meal_item SET is_removed = true");
		day(client, "2026-11-18").andExpect(jsonPath("$.totals.eaten.kcal").value(52.0));
	}

	@Test
	void extrasAreOrderedByMealTypeThenPosition() throws Exception {
		UUID diary = diaryRow("2026-11-18", null);
		entry(diary, "SNACK", 0, "s0", "10.0");
		entry(diary, "DINNER", 0, "d0", "10.0");
		entry(diary, "BREAKFAST", 1, "b1", "10.0");
		entry(diary, "LUNCH", 0, "l0", "10.0");
		entry(diary, "BREAKFAST", 0, "b0", "10.0");
		day(client, "2026-11-18").andExpect(jsonPath("$.extras[*].name").value(contains("b0", "b1", "l0", "d0", "s0")))
			.andExpect(jsonPath("$.extras[0].kind").value("FOOD"))
			.andExpect(jsonPath("$.extras[0].editable").value(false))
			.andExpect(jsonPath("$.extras[0].nutrients.kcal").value(10.0))
			.andExpect(jsonPath("$.extras[0].quantityG").value(100.0))
			.andExpect(jsonPath("$.extras[0].servings").value(nullValue()))
			.andExpect(jsonPath("$.extras[0].loggedAt").value("2026-11-18T08:00:00Z"));
	}

	@Test
	void extraFromAllowedFoodIsEditable() throws Exception {
		Food mine = food(client, "Mine", "100.0");
		Food coachs = food(coach, "Coachs", "100.0");
		Food gone = food(coach, "Gone", "100.0");
		jdbc.update("UPDATE food SET deleted_at = now() WHERE id = ?", gone.getId());
		UUID diary = diaryRow("2026-11-18", null);
		for (Food f : new Food[] { mine, coachs, gone }) {
			entry(diary, "SNACK", 0, f.getName(), "10.0");
			jdbc.update("UPDATE food_diary_entry SET food_id = ? WHERE name = ?", f.getId(), f.getName());
		}
		day(client, "2026-11-18").andExpect(jsonPath("$.extras[?(@.name=='Mine')].editable").value(contains(true)))
			.andExpect(jsonPath("$.extras[?(@.name=='Coachs')].editable").value(contains(true)))
			.andExpect(jsonPath("$.extras[?(@.name=='Gone')].editable").value(contains(false)));
		// Without a current coach the coach's food is no longer allowed.
		jdbc.update("UPDATE coach_client SET status = 'ENDED', ended_at = now() WHERE client_id = ?", client.getId());
		day(client, "2026-11-18").andExpect(jsonPath("$.extras[?(@.name=='Mine')].editable").value(contains(true)))
			.andExpect(jsonPath("$.extras[?(@.name=='Coachs')].editable").value(contains(false)));
	}

	@Test
	void targetOfTheDate() throws Exception {
		target("2026-11-10", 2000);
		target("2026-11-20", 2200);
		day(client, "2026-11-09").andExpect(jsonPath("$.target").value(nullValue()));
		day(client, "2026-11-19").andExpect(jsonPath("$.target.kcal").value(2000))
			.andExpect(jsonPath("$.target.proteinG").value(150.0));
		day(client, "2026-11-20").andExpect(jsonPath("$.target.kcal").value(2200));
	}

	@Test
	void accessMatrix() throws Exception {
		day(client, "2026-11-18").andExpect(status().isOk()).andExpect(jsonPath("$.loggable").value(true));
		day(coach, "2026-11-18").andExpect(status().isOk()).andExpect(jsonPath("$.loggable").value(false));
		jdbc.update("UPDATE coach_client SET status = 'PAUSED' WHERE client_id = ?", client.getId());
		day(coach, "2026-11-18").andExpect(status().isOk()).andExpect(jsonPath("$.loggable").value(false));
		range(coach, "").andExpect(status().isOk());
		AppUser other = fixtures.user(Role.COACH, UserStatus.ACTIVE, "other-coach@x.test");
		AppUser otherClient = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "other@x.test");
		AppUser admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "admin@x.test");
		assertCode(day(other, "2026-11-18"), 404, "CLIENT_NOT_FOUND");
		assertCode(day(otherClient, "2026-11-18"), 404, "CLIENT_NOT_FOUND");
		assertCode(range(other, ""), 404, "CLIENT_NOT_FOUND");
		assertCode(range(otherClient, ""), 404, "CLIENT_NOT_FOUND");
		assertCode(day(admin, "2026-11-18"), 403, "FORBIDDEN");
		assertCode(range(admin, ""), 403, "FORBIDDEN");
		jdbc.update("UPDATE coach_client SET status = 'ENDED', ended_at = now() WHERE client_id = ?", client.getId());
		assertCode(day(coach, "2026-11-18"), 404, "CLIENT_NOT_FOUND");
		assertCode(range(coach, ""), 404, "CLIENT_NOT_FOUND");
		day(client, "2026-11-18").andExpect(status().isOk());
	}

	@Test
	void mealsTickableNeedsLoggablePlanDayAndActiveCoach() throws Exception {
		plan(food(coach, "A", "100.0"));
		// 2026-11-23: the plan day 11-18 is 5 days back, outside the 6b edit window but loggable.
		clock.set(Instant.parse("2026-11-23T09:00:00Z"));
		day(client, "2026-11-18").andExpect(jsonPath("$.mealsTickable").value(true))
			.andExpect(jsonPath("$.mealDay.editable").value(false));
		day(coach, "2026-11-18").andExpect(jsonPath("$.mealsTickable").value(false));
		// No plan day on that date.
		day(client, "2026-11-22").andExpect(jsonPath("$.mealsTickable").value(false));
		jdbc.update("UPDATE coach_client SET status = 'PAUSED' WHERE client_id = ?", client.getId());
		day(client, "2026-11-18").andExpect(jsonPath("$.mealsTickable").value(false));
		jdbc.update("UPDATE coach_client SET status = 'ENDED', ended_at = now() WHERE client_id = ?",
				client.getId());
		day(client, "2026-11-18").andExpect(jsonPath("$.mealsTickable").value(false));
		jdbc.update("UPDATE coach_client SET status = 'ACTIVE', ended_at = NULL WHERE client_id = ?",
				client.getId());
		// 8 days back: no longer loggable.
		clock.set(Instant.parse("2026-11-26T09:00:00Z"));
		day(client, "2026-11-18").andExpect(jsonPath("$.mealsTickable").value(false));
	}

	@Test
	void loggableWindow() throws Exception {
		day(client, "2026-11-18").andExpect(jsonPath("$.loggable").value(true));
		day(client, "2026-11-11").andExpect(jsonPath("$.loggable").value(true));
		day(client, "2026-11-10").andExpect(jsonPath("$.loggable").value(false));
		day(client, "2026-11-19").andExpect(jsonPath("$.loggable").value(false));
		assertCode(day(client, "nope"), 400, "MALFORMED_REQUEST");
	}

	@Test
	void todayFollowsClientTimezone() throws Exception {
		jdbc.update("UPDATE app_user SET timezone = 'Pacific/Auckland' WHERE id = ?", client.getId());
		clock.set(Instant.parse("2026-11-17T12:00:00Z"));
		// UTC is still the 17th; in Auckland (UTC+13) it is already the 18th.
		day(client, "2026-11-18").andExpect(jsonPath("$.today").value("2026-11-18"))
			.andExpect(jsonPath("$.loggable").value(true));
		day(client, "2026-11-19").andExpect(jsonPath("$.loggable").value(false));
	}

	// ---- range

	@Test
	void rangeDefaultsToWeek() throws Exception {
		range(client, "").andExpect(status().isOk())
			.andExpect(jsonPath("$.from").value("2026-11-16"))
			.andExpect(jsonPath("$.to").value("2026-11-22"))
			.andExpect(jsonPath("$.days", hasSize(0)));
	}

	@Test
	void rangeOneParam400() throws Exception {
		range(client, "?from=2026-11-16").andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[?(@.field=='to')].code").value(contains("REQUIRED")));
		range(client, "?to=2026-11-16").andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[?(@.field=='from')].code").value(contains("REQUIRED")));
	}

	@Test
	void rangeOver62Days400() throws Exception {
		range(client, "?from=2026-11-16&to=2026-11-15").andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[?(@.field=='to')].code").value(contains("OUT_OF_RANGE")));
		range(client, "?from=2026-01-01&to=2026-03-04").andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[?(@.field=='to')].code").value(contains("OUT_OF_RANGE")));
		range(client, "?from=2026-01-01&to=2026-03-03").andExpect(status().isOk());
	}

	@Test
	void eatenCountsTicksOfAPreviousCoachsPlan() throws Exception {
		String plan = plan(food(coach, "A", "100.0"));
		tick(plan, 0);
		jdbc.update("UPDATE coach_client SET status = 'ENDED', ended_at = now() WHERE client_id = ?", client.getId());
		AppUser coachB = fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach-b@x.test");
		fixtures.link(coachB, client, RelationshipStatus.ACTIVE);
		day(coachB, "2026-11-18").andExpect(status().isOk())
			.andExpect(jsonPath("$.mealDay").value(nullValue()))
			.andExpect(jsonPath("$.totals.planned").value(nullValue()))
			.andExpect(jsonPath("$.mealsTickable").value(false))
			.andExpect(jsonPath("$.totals.eaten.kcal").value(150.0));
		range(coachB, "?from=2026-11-16&to=2026-11-22").andExpect(status().isOk())
			.andExpect(jsonPath("$.days", hasSize(1)))
			.andExpect(jsonPath("$.days[0].date").value("2026-11-18"))
			.andExpect(jsonPath("$.days[0].eaten.kcal").value(150.0));
	}

	@Test
	void rangeListsDaysWithData() throws Exception {
		String plan = plan(food(coach, "A", "100.0"));
		target("2026-11-01", 2000);
		target("2026-11-19", 2200);
		tick(plan, 0);
		UUID d18 = diaryRow("2026-11-18", null);
		entry(d18, "SNACK", 0, "Apple", "50.0");
		diaryRow("2026-11-17", "only notes");
		UUID d20 = diaryRow("2026-11-20", null);
		entry(d20, "SNACK", 0, "Pear", "40.0");
		// An unticked plan day (index 1, empty) and a date outside the range are not listed.
		diaryRow("2026-11-30", null);
		range(client, "?from=2026-11-16&to=2026-11-22").andExpect(status().isOk())
			.andExpect(jsonPath("$.from").value("2026-11-16"))
			.andExpect(jsonPath("$.to").value("2026-11-22"))
			.andExpect(jsonPath("$.days[*].date").value(contains("2026-11-17", "2026-11-18", "2026-11-20")))
			.andExpect(jsonPath("$.days[0].eaten.kcal").value(0.0))
			.andExpect(jsonPath("$.days[0].target.kcal").value(2000))
			.andExpect(jsonPath("$.days[1].eaten.kcal").value(200.0))
			.andExpect(jsonPath("$.days[1].target.kcal").value(2000))
			.andExpect(jsonPath("$.days[2].eaten.kcal").value(40.0))
			.andExpect(jsonPath("$.days[2].target.kcal").value(2200));
		// A coach other than the plan's coach cannot exist here, so check the ticked-only date appears too.
		jdbc.update("DELETE FROM food_diary WHERE id = ?", d18);
		range(client, "?from=2026-11-18&to=2026-11-18").andExpect(jsonPath("$.days", hasSize(1)))
			.andExpect(jsonPath("$.days[0].eaten.kcal").value(150.0));
	}

}
