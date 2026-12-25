package com.anafitlab.backend.dashboard;

import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.empty;
import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.not;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.math.BigDecimal;
import java.sql.Timestamp;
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

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.client.entity.InviteStatus;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.nutrition.entity.Food;
import com.anafitlab.backend.nutrition.entity.FoodSource;
import com.anafitlab.backend.nutrition.repository.FoodRepository;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.MutableClock;
import com.anafitlab.backend.support.TestFixtures;

import tools.jackson.databind.ObjectMapper;

/** GET /coach/dashboard: scope, per-client dates, tiles, Today, attention reasons and access. */
class CoachDashboardTest extends IntegrationTestBase {

	/** Wednesday 2026-12-09 for Europe/Bucharest clients; the week is 7-13 December. */
	private static final Instant NOW = Instant.parse("2026-12-09T09:00:00Z");

	@Autowired
	MockMvc mockMvc;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	JdbcTemplate jdbc;

	@Autowired
	FoodRepository foods;

	@Autowired
	ObjectMapper json;

	@Autowired
	MutableClock clock;

	private AppUser coach;

	@BeforeEach
	void setUp() {
		clock.set(NOW);
		coach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach@x.test");
	}

	// ---- helpers

	private ResultActions dashboard(AppUser actor) throws Exception {
		return mockMvc.perform(get("/api/v1/coach/dashboard").header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor)));
	}

	private AppUser clientOf(AppUser forCoach, String first, String last, RelationshipStatus status) {
		AppUser c = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, first.toLowerCase() + "@x.test", first, last);
		fixtures.link(forCoach, c, status);
		return c;
	}

	private AppUser client(String first) {
		return clientOf(coach, first, "Client", RelationshipStatus.ACTIVE);
	}

	private UUID workout(AppUser from, AppUser client, String name, String date, String status, String startTime) {
		UUID id = UUID.randomUUID();
		Instant at = Instant.parse("2026-12-01T10:00:00Z");
		boolean completed = status.equals("COMPLETED");
		jdbc.update("INSERT INTO workout (id, coach_id, name, client_id, scheduled_date, start_time, duration_minutes,"
				+ " status, created_at, updated_at, started_at, completed_at)"
				+ " VALUES (?, ?, ?, ?, ?::date, ?::time, ?, ?, now(), ?, ?, ?)", id, from.getId(), name,
				client.getId(), date, startTime, startTime == null ? null : 60, status, Timestamp.from(at),
				completed ? Timestamp.from(at.minusSeconds(3600)) : null, completed ? Timestamp.from(at) : null);
		return id;
	}

	private UUID workout(AppUser client, String name, String date, String status) {
		return workout(coach, client, name, date, status, null);
	}

	private void target(AppUser client, String from, int kcal) {
		jdbc.update("""
				INSERT INTO nutrition_target (client_id, valid_from, valid_to, kcal, protein_g, carbs_g, fat_g, origin)
				VALUES (?, ?::date, NULL, ?, 150.0, 200.5, 60.0, 'CALCULATED')""", client.getId(), from, kcal);
	}

	private UUID diaryRow(AppUser client, String date) {
		UUID id = UUID.randomUUID();
		jdbc.update("INSERT INTO food_diary (id, client_id, date) VALUES (?, ?, ?::date)", id, client.getId(), date);
		return id;
	}

	private void eat(AppUser client, String date, String kcal) {
		UUID diary = diaryRow(client, date);
		jdbc.update("""
				INSERT INTO food_diary_entry (diary_id, meal_type, position, kind, name, quantity_g, kcal, protein_g,
				carbs_g, fat_g, fibre_g, logged_at) VALUES (?, 'SNACK', 0, 'FOOD', 'Apple', 100.0, ?::numeric, 1.0, 2.0,
				3.0, 0.5, '2026-12-09T08:00:00Z')""", diary, kcal);
	}

	/** A 2-day plan (Rice 150 g = 150 kcal and Oil 100 g = 900 kcal, the oil removed) assigned from the date. */
	private String plan(AppUser client, String startDate) throws Exception {
		Food rice = food("Rice", "100.0");
		Food oil = food("Oil", "900.0");
		String created = mockMvc
			.perform(post("/api/v1/meal-plans").header(HttpHeaders.AUTHORIZATION, fixtures.bearer(coach))
				.contentType(MediaType.APPLICATION_JSON)
				.content("{\"name\":\"Cut\",\"description\":null,\"cycleDays\":2}"))
			.andExpect(status().isCreated())
			.andReturn()
			.getResponse()
			.getContentAsString();
		String template = json.readTree(created).get("id").asString();
		for (int day = 0; day < 2; day++) {
			mockMvc
				.perform(put("/api/v1/meal-plans/" + template + "/days/" + day)
					.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(coach))
					.contentType(MediaType.APPLICATION_JSON)
					.content("{\"notes\":null,\"meals\":[{\"mealType\":\"LUNCH\",\"name\":\"Lunch\",\"items\":"
							+ "[{\"kind\":\"FOOD\",\"foodId\":\"" + rice.getId() + "\",\"quantityG\":150},"
							+ "{\"kind\":\"FOOD\",\"foodId\":\"" + oil.getId() + "\",\"quantityG\":100}]}]}"))
				.andExpect(status().isOk());
		}
		String assigned = mockMvc
			.perform(post("/api/v1/meal-plans/" + template + "/assign")
				.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(coach))
				.contentType(MediaType.APPLICATION_JSON)
				.content("{\"clientId\":\"" + client.getId() + "\",\"startDate\":\"2026-12-09\",\"lengthDays\":2}"))
			.andExpect(status().isCreated())
			.andReturn()
			.getResponse()
			.getContentAsString();
		String planId = json.readTree(assigned).get("id").asString();
		// Assigning needs a start from today; move it back so day 0 can be in the past.
		jdbc.update("UPDATE meal_plan SET start_date = ?::date WHERE id = ?::uuid", startDate, planId);
		jdbc.update("""
				UPDATE meal_item SET is_removed = true WHERE kcal >= 800 AND meal_id IN (
				SELECT m.id FROM meal m JOIN meal_plan_day d ON d.id = m.meal_plan_day_id
				WHERE d.meal_plan_id = ?::uuid)""", planId);
		return planId;
	}

	private void tick(String planId, int dayIndex) {
		jdbc.update("""
				UPDATE meal SET eaten_at = '2026-12-09T10:00:00Z' WHERE meal_plan_day_id IN (
				SELECT id FROM meal_plan_day WHERE meal_plan_id = ?::uuid AND day_index = ?)""", planId, dayIndex);
	}

	private Food food(String name, String kcal100g) {
		Food f = new Food();
		f.setOwnerId(coach.getId());
		f.setSource(FoodSource.COACH);
		f.setName(name);
		f.setKcal100g(new BigDecimal(kcal100g));
		f.setProtein100g(new BigDecimal("10.0"));
		f.setCarbs100g(new BigDecimal("20.0"));
		f.setFat100g(new BigDecimal("5.0"));
		return foods.saveAndFlush(f);
	}

	// ---- scope

	@Test
	void coachSeesOnlyOwnClients() throws Exception {
		AppUser coachB = fixtures.user(Role.COACH, UserStatus.ACTIVE, "b@x.test");
		AppUser theirs = clientOf(coachB, "Theirs", "Client", RelationshipStatus.ACTIVE);
		workout(coachB, theirs, "B1", "2026-12-01", "PLANNED", null);
		workout(coachB, theirs, "B2", "2026-12-09", "PLANNED", null);
		dashboard(coach).andExpect(status().isOk())
			.andExpect(jsonPath("$.clients.active").value(0))
			.andExpect(jsonPath("$.attention", empty()))
			.andExpect(jsonPath("$.today", empty()))
			.andExpect(jsonPath("$.week.workoutsScheduled").value(0));
	}

	@Test
	void pausedCountedNotListed() throws Exception {
		AppUser paused = clientOf(coach, "Pia", "Paused", RelationshipStatus.PAUSED);
		AppUser ended = clientOf(coach, "Eve", "Ended", RelationshipStatus.ACTIVE);
		jdbc.update("UPDATE coach_client SET status = 'ENDED', ended_at = now() WHERE client_id = ?", ended.getId());
		workout(paused, "Missed", "2026-12-03", "PLANNED");
		workout(paused, "Today", "2026-12-09", "PLANNED");
		workout(ended, "Missed", "2026-12-03", "PLANNED");
		dashboard(coach).andExpect(status().isOk())
			.andExpect(jsonPath("$.clients.active").value(0))
			.andExpect(jsonPath("$.clients.paused").value(1))
			.andExpect(jsonPath("$.attention", empty()))
			.andExpect(jsonPath("$.today", empty()))
			.andExpect(jsonPath("$.week.workoutsScheduled").value(0))
			.andExpect(jsonPath("$.foodToday.withTarget").value(0));
	}

	// ---- reasons

	@Test
	void reasonsAndOrder() throws Exception {
		AppUser a = client("Ana");
		AppUser b = client("Bob");
		workout(a, "Missed 1", "2026-12-01", "PLANNED");
		workout(a, "Missed 2", "2026-12-05", "PLANNED");
		workout(a, "Ahead", "2026-12-12", "PLANNED");
		target(a, "2026-11-01", 2000);
		dashboard(coach).andExpect(status().isOk())
			.andExpect(jsonPath("$.attention", hasSize(2)))
			.andExpect(jsonPath("$.attention[0].kind").value("CLIENT"))
			.andExpect(jsonPath("$.attention[0].id").value(a.getId().toString()))
			.andExpect(jsonPath("$.attention[0].name").value("Ana Client"))
			.andExpect(jsonPath("$.attention[0].reasons", hasSize(2)))
			.andExpect(jsonPath("$.attention[0].reasons[0].type").value("MISSED_WORKOUTS"))
			.andExpect(jsonPath("$.attention[0].reasons[0].count").value(2))
			.andExpect(jsonPath("$.attention[0].reasons[0].since").value("2026-12-01"))
			.andExpect(jsonPath("$.attention[0].reasons[1].type").value("NO_FOOD_LOGGED"))
			.andExpect(jsonPath("$.attention[0].reasons[1].count").value(3))
			.andExpect(jsonPath("$.attention[1].id").value(b.getId().toString()))
			.andExpect(jsonPath("$.attention[1].reasons[*].type", contains("NOTHING_SCHEDULED")));
	}

	@Test
	void notesOnlyDiaryIsNotLogged() throws Exception {
		AppUser a = client("Ana");
		workout(a, "Ahead", "2026-12-10", "PLANNED");
		target(a, "2026-11-01", 2000);
		for (String day : new String[] { "2026-12-07", "2026-12-08", "2026-12-09" }) {
			diaryRow(a, day);
		}
		dashboard(coach).andExpect(status().isOk())
			.andExpect(jsonPath("$.attention[0].reasons[*].type", contains("NO_FOOD_LOGGED")))
			.andExpect(jsonPath("$.foodToday.logged").value(0))
			.andExpect(jsonPath("$.foodToday.withTarget").value(1));
	}

	@Test
	void tickedMealsCountAsLoggedFood() throws Exception {
		AppUser a = client("Ana");
		workout(a, "Ahead", "2026-12-10", "PLANNED");
		target(a, "2026-11-01", 2000);
		// Day 0 (12-08) stays unticked; day 1 (12-09, today) is ticked, with a diary entry the same day.
		String plan = plan(a, "2026-12-08");
		tick(plan, 1);
		eat(a, "2026-12-09", "50.0");
		dashboard(coach).andExpect(status().isOk())
			.andExpect(jsonPath("$.foodToday.logged").value(1))
			.andExpect(jsonPath("$.foodToday.withTarget").value(1))
			.andExpect(jsonPath("$.attention", empty()));
	}

	@Test
	void tickedMealAloneCountsAsLoggedFood() throws Exception {
		AppUser a = client("Ana");
		workout(a, "Ahead", "2026-12-10", "PLANNED");
		target(a, "2026-11-01", 2000);
		// The only food in the last 3 days is the ticked meal on day 1 (12-09, today): no diary entry at all.
		tick(plan(a, "2026-12-08"), 1);
		dashboard(coach).andExpect(status().isOk())
			.andExpect(jsonPath("$.foodToday.logged").value(1))
			.andExpect(jsonPath("$.foodToday.withTarget").value(1))
			.andExpect(jsonPath("$.attention[*].reasons[*].type", not(hasItem("NO_FOOD_LOGGED"))));
	}

	@Test
	void offTargetUsesTickedItemsPlusEntriesWithoutRemovedItems() throws Exception {
		AppUser a = client("Ana");
		workout(a, "Ahead", "2026-12-10", "PLANNED");
		target(a, "2026-11-01", 1000);
		// 12-08: ticked rice 150 + entry 850 = 1000 (on target); the removed oil (900) must not count.
		tick(plan(a, "2026-12-08"), 0);
		eat(a, "2026-12-08", "850.0");
		eat(a, "2026-12-07", "2000.0");
		eat(a, "2026-12-06", "2000.0");
		eat(a, "2026-12-09", "200.0");
		dashboard(coach).andExpect(status().isOk())
			.andExpect(jsonPath("$.attention[0].reasons[*].type", contains("OFF_TARGET")))
			.andExpect(jsonPath("$.attention[0].reasons[0].count").value(1))
			.andExpect(jsonPath("$.attention[0].reasons[0].ofDays").value(3));
	}

	@Test
	void noFoodSinceStaysInsideClientsOwnWindow() throws Exception {
		clock.set(Instant.parse("2026-12-09T11:30:00Z"));
		AppUser auckland = client("Aka");
		AppUser la = client("Lou");
		jdbc.update("UPDATE app_user SET timezone = 'Pacific/Auckland' WHERE id = ?", auckland.getId());
		jdbc.update("UPDATE app_user SET timezone = 'America/Los_Angeles' WHERE id = ?", la.getId());
		workout(auckland, "Ahead", "2026-12-10", "PLANNED");
		target(auckland, "2026-11-01", 2000);
		// Auckland's today is 12-10, so its window starts 11-26; 11-25 is inside LA's window only.
		eat(auckland, "2026-11-25", "1800.0");
		dashboard(coach).andExpect(status().isOk())
			.andExpect(jsonPath("$.attention[?(@.id == '" + auckland.getId() + "')].reasons[0].type",
					contains("NO_FOOD_LOGGED")))
			.andExpect(jsonPath("$.attention[?(@.id == '" + auckland.getId() + "')].reasons[0].since",
					contains(nullValue())));
	}

	@Test
	void otherCoachesWorkoutsIgnored() throws Exception {
		AppUser coachB = fixtures.user(Role.COACH, UserStatus.ACTIVE, "b@x.test");
		AppUser a = client("Ana");
		workout(coachB, a, "B past", "2026-12-05", "PLANNED", null);
		workout(coachB, a, "B ahead", "2026-12-11", "PLANNED", null);
		dashboard(coach).andExpect(status().isOk())
			.andExpect(jsonPath("$.attention[0].reasons[*].type", contains("NOTHING_SCHEDULED")))
			.andExpect(jsonPath("$.week.workoutsScheduled").value(0))
			.andExpect(jsonPath("$.today", empty()));
	}

	// ---- tiles and Today

	@Test
	void tilesCountActiveClientsOnly() throws Exception {
		AppUser a = client("Ana");
		AppUser b = client("Bob");
		AppUser paused = clientOf(coach, "Pia", "Paused", RelationshipStatus.PAUSED);
		AppUser coachB = fixtures.user(Role.COACH, UserStatus.ACTIVE, "b@x.test");
		workout(a, "Mon", "2026-12-07", "COMPLETED");
		workout(a, "Tue", "2026-12-08", "PLANNED");
		workout(a, "Last week", "2026-12-06", "COMPLETED");
		workout(b, "Thu", "2026-12-10", "PLANNED");
		workout(paused, "Mon", "2026-12-07", "COMPLETED");
		workout(coachB, a, "Other", "2026-12-07", "COMPLETED", null);
		target(a, "2026-11-01", 2000);
		target(b, "2026-11-01", 2000);
		target(paused, "2026-11-01", 2000);
		eat(a, "2026-12-09", "1900.0");
		eat(paused, "2026-12-09", "1900.0");
		fixtures.invite(coach, "Lia", "lia@x.test", InviteStatus.PENDING, NOW.plusSeconds(86400));
		dashboard(coach).andExpect(status().isOk())
			.andExpect(jsonPath("$.clients.active").value(2))
			.andExpect(jsonPath("$.clients.paused").value(1))
			.andExpect(jsonPath("$.clients.invited").value(1))
			.andExpect(jsonPath("$.week.workoutsScheduled").value(3))
			.andExpect(jsonPath("$.week.workoutsCompleted").value(1))
			.andExpect(jsonPath("$.foodToday.logged").value(1))
			.andExpect(jsonPath("$.foodToday.withTarget").value(2));
	}

	@Test
	void todayOrderedByTimeThenName() throws Exception {
		AppUser zed = client("Zed");
		AppUser ana = client("Ana");
		AppUser bob = client("Bob");
		workout(coach, zed, "Evening", "2026-12-09", "PLANNED", "18:00");
		workout(coach, ana, "Morning", "2026-12-09", "COMPLETED", "09:00");
		workout(coach, bob, "Anytime", "2026-12-09", "PLANNED", null);
		workout(coach, bob, "Tomorrow", "2026-12-10", "PLANNED", "07:00");
		dashboard(coach).andExpect(status().isOk())
			.andExpect(jsonPath("$.today", hasSize(3)))
			.andExpect(jsonPath("$.today[0].clientName").value("Ana Client"))
			.andExpect(jsonPath("$.today[0].workout.name").value("Morning"))
			.andExpect(jsonPath("$.today[0].workout.status").value("COMPLETED"))
			.andExpect(jsonPath("$.today[0].workout.startTime").value("09:00"))
			.andExpect(jsonPath("$.today[1].clientName").value("Zed Client"))
			.andExpect(jsonPath("$.today[2].clientName").value("Bob Client"))
			.andExpect(jsonPath("$.today[2].workout.startTime").value(nullValue()));
	}

	@Test
	void eachClientUsesOwnToday() throws Exception {
		clock.set(Instant.parse("2026-12-09T11:30:00Z"));
		AppUser auckland = client("Aka");
		AppUser la = client("Lou");
		jdbc.update("UPDATE app_user SET timezone = 'Pacific/Auckland' WHERE id = ?", auckland.getId());
		jdbc.update("UPDATE app_user SET timezone = 'America/Los_Angeles' WHERE id = ?", la.getId());
		workout(auckland, "Auck 09", "2026-12-09", "PLANNED");
		workout(auckland, "Auck 10", "2026-12-10", "PLANNED");
		workout(la, "LA 09", "2026-12-09", "PLANNED");
		workout(la, "LA 10", "2026-12-10", "PLANNED");
		dashboard(coach).andExpect(status().isOk())
			.andExpect(jsonPath("$.today", hasSize(2)))
			.andExpect(jsonPath("$.today[?(@.clientId == '" + auckland.getId() + "')].workout.name",
					contains("Auck 10")))
			.andExpect(jsonPath("$.today[?(@.clientId == '" + la.getId() + "')].workout.name", contains("LA 09")));
	}

	// ---- avatars

	@Test
	void showsAvatars() throws Exception {
		AppUser ana = client("Ana");
		AppUser bob = client("Bob");
		jdbc.update("UPDATE app_user SET avatar = 'coach-bear' WHERE id = ?", ana.getId());
		workout(coach, ana, "Morning", "2026-12-09", "PLANNED", "09:00");
		workout(coach, bob, "Evening", "2026-12-09", "PLANNED", "18:00");
		workout(ana, "Missed", "2026-12-01", "PLANNED");
		workout(bob, "Missed", "2026-12-01", "PLANNED");
		fixtures.invite(coach, "Zoe", "zoe@x.test", InviteStatus.PENDING, Instant.parse("2026-12-05T10:00:00Z"));
		dashboard(coach).andExpect(status().isOk())
			.andExpect(jsonPath("$.today[0].clientAvatar").value("coach-bear"))
			.andExpect(jsonPath("$.today[1].clientAvatar").value(nullValue()))
			.andExpect(jsonPath("$.attention[?(@.name == 'Ana Client')].avatar", contains("coach-bear")))
			.andExpect(jsonPath("$.attention[?(@.name == 'Bob Client')].avatar", contains(nullValue())))
			.andExpect(jsonPath("$.attention[?(@.name == 'Zoe')].avatar", contains(nullValue())));
	}

	// ---- invitations

	@Test
	void invitationsOnlyOwnExpiredWithEmailFallback() throws Exception {
		AppUser coachB = fixtures.user(Role.COACH, UserStatus.ACTIVE, "b@x.test");
		fixtures.invite(coach, null, "maria@x.test", InviteStatus.PENDING, Instant.parse("2026-12-05T10:00:00Z"));
		fixtures.invite(coach, "Valid", "valid@x.test", InviteStatus.PENDING, NOW.plusSeconds(86400));
		fixtures.invite(coachB, "Theirs", "theirs@x.test", InviteStatus.PENDING, Instant.parse("2026-12-05T10:00:00Z"));
		dashboard(coach).andExpect(status().isOk())
			.andExpect(jsonPath("$.clients.invited").value(2))
			.andExpect(jsonPath("$.attention", hasSize(1)))
			.andExpect(jsonPath("$.attention[0].kind").value("INVITATION"))
			.andExpect(jsonPath("$.attention[0].name").value("maria@x.test"))
			.andExpect(jsonPath("$.attention[0].reasons[0].type").value("INVITATION_EXPIRED"))
			.andExpect(jsonPath("$.attention[0].reasons[0].since").value("2026-12-05"));
	}

	// ---- access

	@Test
	void nonCoachGets403() throws Exception {
		dashboard(fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "c@x.test")).andExpect(status().isForbidden());
		dashboard(fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "admin@x.test")).andExpect(status().isForbidden());
		mockMvc.perform(get("/api/v1/coach/dashboard")).andExpect(status().isUnauthorized());
	}

}
