package com.anafitlab.backend.overview;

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
import java.util.List;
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
import com.jayway.jsonpath.JsonPath;

import tools.jackson.databind.ObjectMapper;

/** GET /clients/{id}/overview: access, dates, nutrition, week and workouts. */
class ClientOverviewTest extends IntegrationTestBase {

	/** Wednesday 2026-12-09 for the client (Europe/Bucharest); the week is 7-13 December. */
	private static final Instant NOW = Instant.parse("2026-12-09T09:00:00Z");

	private static final String[] EXERCISES = { "e0000000-0000-4000-8000-000000000001",
			"e0000000-0000-4000-8000-000000000002", "e0000000-0000-4000-8000-000000000003",
			"e0000000-0000-4000-8000-000000000004", "e0000000-0000-4000-8000-000000000005" };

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

	private ResultActions overview(AppUser actor, String query) throws Exception {
		return mockMvc.perform(auth(get("/api/v1/clients/" + client.getId() + "/overview" + query), actor));
	}

	private static void assertCode(ResultActions result, int status, String code) throws Exception {
		result.andExpect(status().is(status)).andExpect(jsonPath("$.code").value(code));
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

	/** A plan starting 2026-12-09 whose day 0 has one lunch with one item of 150 g; returns the plan id. */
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
				.content("{\"notes\":null,\"meals\":[{\"mealType\":\"LUNCH\",\"name\":\"Big lunch\",\"items\":"
						+ "[{\"kind\":\"FOOD\",\"foodId\":\"" + f.getId() + "\",\"quantityG\":150}]}]}"))
			.andExpect(status().isOk());
		String assigned = mockMvc
			.perform(auth(post("/api/v1/meal-plans/" + template + "/assign"), coach)
				.contentType(MediaType.APPLICATION_JSON)
				.content("{\"clientId\":\"" + client.getId() + "\",\"startDate\":\"2026-12-09\",\"lengthDays\":3}"))
			.andExpect(status().isCreated())
			.andReturn()
			.getResponse()
			.getContentAsString();
		return json.readTree(assigned).get("id").asString();
	}

	private void tick(String planId) {
		jdbc.update("""
				UPDATE meal SET eaten_at = '2026-12-09T10:00:00Z' WHERE meal_plan_day_id IN (
				SELECT id FROM meal_plan_day WHERE meal_plan_id = ?::uuid AND day_index = 0)""", planId);
	}

	private UUID diaryRow(String date) {
		UUID id = UUID.randomUUID();
		jdbc.update("INSERT INTO food_diary (id, client_id, date) VALUES (?, ?, ?::date)", id, client.getId(), date);
		return id;
	}

	private void entry(UUID diary, String mealType, int position, String name, String kcal) {
		jdbc.update("""
				INSERT INTO food_diary_entry (diary_id, meal_type, position, kind, name, quantity_g, kcal, protein_g,
				carbs_g, fat_g, fibre_g, logged_at) VALUES (?, ?, ?, 'FOOD', ?, 100.0, ?::numeric, 1.0, 2.0, 3.0, 0.5,
				'2026-12-09T08:00:00Z')""", diary, mealType, position, name, kcal);
	}

	private void target(String from, String to, int kcal) {
		jdbc.update("""
				INSERT INTO nutrition_target (client_id, valid_from, valid_to, kcal, protein_g, carbs_g, fat_g, origin)
				VALUES (?, ?::date, ?::date, ?, 150.0, 200.5, 60.0, 'CALCULATED')""", client.getId(), from,
				to, kcal);
	}

	/** A dated workout of the client from the given coach, with {@code exercises} exercises of two sets. */
	private UUID workout(AppUser from, String name, String date, String status, int exercises) {
		UUID id = UUID.randomUUID();
		Instant at = Instant.parse("2026-12-01T10:00:00Z");
		boolean completed = status.equals("COMPLETED");
		boolean started = completed || status.equals("IN_PROGRESS");
		jdbc.update("INSERT INTO workout (id, coach_id, name, client_id, scheduled_date, status, created_at, updated_at,"
				+ " started_at, completed_at) VALUES (?, ?, ?, ?, ?::date, ?, now(), ?, ?, ?)", id, from.getId(), name,
				client.getId(), date, status, java.sql.Timestamp.from(at),
				started ? java.sql.Timestamp.from(at.minusSeconds(3600)) : null,
				completed ? java.sql.Timestamp.from(at) : null);
		for (int position = 1; position <= exercises; position++) {
			UUID weId = UUID.randomUUID();
			jdbc.update("INSERT INTO workout_exercise (id, workout_id, exercise_id, position) VALUES (?, ?, ?::uuid, ?)",
					weId, id, EXERCISES[position - 1], position);
			for (int n = 1; n <= 2; n++) {
				jdbc.update("INSERT INTO workout_set (id, workout_exercise_id, set_number, set_type, planned_reps,"
						+ " planned_weight_kg) VALUES (gen_random_uuid(), ?, ?, 'WORKING', 10, 50)", weId, n);
			}
		}
		return id;
	}

	private UUID workout(AppUser from, String name, String date, String status) {
		return workout(from, name, date, status, 1);
	}

	// ---- access

	@Test
	void clientSeesOwnOverview() throws Exception {
		overview(client, "").andExpect(status().isOk())
			.andExpect(jsonPath("$.date").value("2026-12-09"))
			.andExpect(jsonPath("$.canAct").value(true))
			.andExpect(jsonPath("$.week.days", hasSize(7)));
	}

	@Test
	void activeCoachReads() throws Exception {
		overview(coach, "").andExpect(status().isOk()).andExpect(jsonPath("$.canAct").value(false));
	}

	@Test
	void pausedCoachReads() throws Exception {
		jdbc.update("UPDATE coach_client SET status = 'PAUSED' WHERE client_id = ?", client.getId());
		overview(coach, "").andExpect(status().isOk()).andExpect(jsonPath("$.canAct").value(false));
	}

	@Test
	void endedCoachGets404() throws Exception {
		jdbc.update("UPDATE coach_client SET status = 'ENDED', ended_at = now() WHERE client_id = ?", client.getId());
		assertCode(overview(coach, ""), 404, "CLIENT_NOT_FOUND");
	}

	@Test
	void otherCoachGets404() throws Exception {
		AppUser other = fixtures.user(Role.COACH, UserStatus.ACTIVE, "other@x.test");
		assertCode(overview(other, ""), 404, "CLIENT_NOT_FOUND");
		// Access is checked before the date, so a stranger learns nothing from a bad date.
		assertCode(overview(other, "?date=2027-01-01"), 404, "CLIENT_NOT_FOUND");
	}

	@Test
	void adminGets403() throws Exception {
		AppUser admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "admin@x.test");
		assertCode(overview(admin, ""), 403, "FORBIDDEN");
	}

	@Test
	void unauthenticatedGets401() throws Exception {
		mockMvc.perform(get("/api/v1/clients/" + client.getId() + "/overview")).andExpect(status().isUnauthorized());
	}

	// ---- dates

	@Test
	void futureDateGives400() throws Exception {
		overview(client, "?date=2026-12-10").andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("VALIDATION_FAILED"))
			.andExpect(jsonPath("$.errors[0].field").value("date"))
			.andExpect(jsonPath("$.errors[0].code").value("OUT_OF_RANGE"));
		overview(client, "?date=2026-12-09").andExpect(status().isOk());
	}

	@Test
	void malformedDateGives400() throws Exception {
		assertCode(overview(client, "?date=09-12-2026"), 400, "MALFORMED_REQUEST");
	}

	@Test
	void defaultDateIsClientToday() throws Exception {
		jdbc.update("UPDATE app_user SET timezone = 'Pacific/Auckland' WHERE id = ?", client.getId());
		clock.set(Instant.parse("2026-12-09T12:00:00Z"));
		overview(client, "").andExpect(status().isOk())
			.andExpect(jsonPath("$.date").value("2026-12-10"))
			.andExpect(jsonPath("$.today").value("2026-12-10"))
			.andExpect(jsonPath("$.weekStart").value("2026-12-07"));
		overview(coach, "").andExpect(status().isOk())
			.andExpect(jsonPath("$.date").value("2026-12-10"))
			.andExpect(jsonPath("$.today").value("2026-12-10"))
			.andExpect(jsonPath("$.weekStart").value("2026-12-07"));
	}

	// ---- nutrition

	@Test
	void eatenEqualsDiaryDay() throws Exception {
		String plan = plan(food("Rice", "100.0"));
		tick(plan);
		entry(diaryRow("2026-12-09"), "SNACK", 0, "Apple", "52.0");
		String diary = mockMvc
			.perform(auth(get("/api/v1/clients/" + client.getId() + "/diary/2026-12-09"), client))
			.andReturn()
			.getResponse()
			.getContentAsString();
		Object diaryKcal = JsonPath.read(diary, "$.totals.eaten.kcal");
		overview(client, "?date=2026-12-09").andExpect(status().isOk())
			.andExpect(jsonPath("$.day.eaten.kcal").value(diaryKcal))
			.andExpect(jsonPath("$.day.eaten.kcal").value(202.0))
			.andExpect(jsonPath("$.day.meals", hasSize(1)))
			.andExpect(jsonPath("$.day.meals[0].name").value("Big lunch"))
			.andExpect(jsonPath("$.day.meals[0].mealType").value("LUNCH"))
			.andExpect(jsonPath("$.day.meals[0].eaten").value(true))
			.andExpect(jsonPath("$.day.meals[0].foods[0]").value("Rice"))
			.andExpect(jsonPath("$.day.meals[0].moreFoods").value(0))
			.andExpect(jsonPath("$.day.meals[0].kcal").value(150.0))
			.andExpect(jsonPath("$.day.extras.count").value(1))
			.andExpect(jsonPath("$.day.extras.kcal").value(52.0));
	}

	@Test
	void untickedPlanMealIsNotEaten() throws Exception {
		plan(food("Rice", "100.0"));
		overview(client, "").andExpect(jsonPath("$.day.meals[0].eaten").value(false))
			.andExpect(jsonPath("$.day.eaten.kcal").value(0.0));
	}

	@Test
	void noPlanDayGroupsEntriesByMealType() throws Exception {
		UUID diary = diaryRow("2026-12-09");
		entry(diary, "BREAKFAST", 0, "Oats", "100.0");
		entry(diary, "BREAKFAST", 1, "Milk", "50.0");
		entry(diary, "SNACK", 0, "Apple", "52.0");
		overview(client, "").andExpect(status().isOk())
			.andExpect(jsonPath("$.day.meals", hasSize(2)))
			.andExpect(jsonPath("$.day.meals[0].name").value(nullValue()))
			.andExpect(jsonPath("$.day.meals[0].mealType").value("BREAKFAST"))
			.andExpect(jsonPath("$.day.meals[0].foods", contains("Oats", "Milk")))
			.andExpect(jsonPath("$.day.meals[0].kcal").value(150.0))
			.andExpect(jsonPath("$.day.meals[0].eaten").value(true))
			.andExpect(jsonPath("$.day.meals[1].mealType").value("SNACK"))
			.andExpect(jsonPath("$.day.extras.count").value(0))
			.andExpect(jsonPath("$.day.extras.kcal").value(0.0))
			.andExpect(jsonPath("$.day.eaten.kcal").value(202.0));
	}

	@Test
	void targetChangeMidWeekStepsTheLine() throws Exception {
		target("2026-12-07", "2026-12-09", 2000);
		target("2026-12-10", null, 2200);
		overview(client, "").andExpect(status().isOk())
			.andExpect(jsonPath("$.week.days[*].targetKcal", contains(2000, 2000, 2000, 2200, 2200, 2200, 2200)))
			.andExpect(jsonPath("$.day.target.kcal").value(2000));
	}

	@Test
	void noTargetGivesNulls() throws Exception {
		overview(client, "").andExpect(jsonPath("$.day.target").value(nullValue()))
			.andExpect(jsonPath("$.week.days[0].targetKcal").value(nullValue()));
	}

	@Test
	void futureDaysHaveNullEaten() throws Exception {
		entry(diaryRow("2026-12-08"), "SNACK", 0, "Apple", "52.0");
		overview(client, "").andExpect(status().isOk())
			.andExpect(jsonPath("$.week.days[0].eatenKcal").value(0.0))
			.andExpect(jsonPath("$.week.days[1].eatenKcal").value(52.0))
			.andExpect(jsonPath("$.week.days[2].eatenKcal").value(0.0))
			.andExpect(jsonPath("$.week.days[3].eatenKcal").value(nullValue()))
			.andExpect(jsonPath("$.week.days[6].eatenKcal").value(nullValue()));
	}

	// ---- workouts

	@Test
	void workoutVisibilityFollowsViewer() throws Exception {
		AppUser coachB = fixtures.user(Role.COACH, UserStatus.ACTIVE, "b@x.test");
		workout(coachB, "B session", "2026-12-09", "PLANNED");
		workout(coach, "A session", "2026-12-09", "PLANNED");
		overview(client, "").andExpect(jsonPath("$.day.workouts[*].workout.name", contains("A session")));
		overview(coach, "").andExpect(jsonPath("$.day.workouts[*].workout.name", contains("A session")));

		jdbc.update("UPDATE coach_client SET status = 'ENDED', ended_at = now() WHERE client_id = ?", client.getId());
		overview(client, "").andExpect(jsonPath("$.day.workouts", hasSize(2))).andExpect(jsonPath("$.canAct").value(false));
	}

	@Test
	void missedOnlyForClientToday() throws Exception {
		UUID missed = workout(coach, "Missed", "2026-12-08", "PLANNED");
		overview(client, "").andExpect(jsonPath("$.day.missed[0].workout.id").value(missed.toString()))
			.andExpect(jsonPath("$.day.missed[0].workout.missed").value(true));
		overview(client, "?date=2026-12-08").andExpect(jsonPath("$.day.missed", empty()))
			.andExpect(jsonPath("$.day.workouts", hasSize(1)));
		overview(coach, "").andExpect(jsonPath("$.day.missed", empty()));
	}

	@Test
	void inProgressOnlyForClient() throws Exception {
		UUID running = workout(coach, "Running", "2026-12-09", "IN_PROGRESS");
		overview(client, "").andExpect(jsonPath("$.inProgress.id").value(running.toString()))
			.andExpect(jsonPath("$.day.workouts", empty()));
		overview(coach, "").andExpect(jsonPath("$.inProgress").value(nullValue()))
			.andExpect(jsonPath("$.day.workouts[*].workout.id", contains(running.toString())));
	}

	@Test
	void weekCountsAndNext() throws Exception {
		workout(coach, "Mon", "2026-12-07", "COMPLETED");
		workout(coach, "Tue", "2026-12-08", "SKIPPED");
		UUID fri = workout(coach, "Fri", "2026-12-11", "PLANNED");
		overview(client, "").andExpect(status().isOk())
			.andExpect(jsonPath("$.week.workoutsScheduled").value(3))
			.andExpect(jsonPath("$.week.workoutsCompleted").value(1))
			.andExpect(jsonPath("$.week.days[0].workoutCompleted").value(true))
			.andExpect(jsonPath("$.week.days[1].workoutCompleted").value(false))
			.andExpect(jsonPath("$.week.next.id").value(fri.toString()))
			.andExpect(jsonPath("$.week.next.name").value("Fri"))
			.andExpect(jsonPath("$.week.next.date").value("2026-12-11"));
	}

	@Test
	void weekCountsAndNextIgnoreOtherCoachesWorkouts() throws Exception {
		AppUser coachB = fixtures.user(Role.COACH, UserStatus.ACTIVE, "b2@x.test");
		workout(coach, "A done", "2026-12-07", "COMPLETED");
		UUID aFri = workout(coach, "A Fri", "2026-12-11", "PLANNED");
		workout(coachB, "B done", "2026-12-08", "COMPLETED");
		workout(coachB, "B Thu", "2026-12-10", "PLANNED");
		for (AppUser viewer : List.of(coach, client)) {
			overview(viewer, "").andExpect(status().isOk())
				.andExpect(jsonPath("$.week.workoutsScheduled").value(2))
				.andExpect(jsonPath("$.week.workoutsCompleted").value(1))
				.andExpect(jsonPath("$.week.days[0].workoutCompleted").value(true))
				.andExpect(jsonPath("$.week.days[1].workoutCompleted").value(false))
				.andExpect(jsonPath("$.week.next.id").value(aFri.toString()))
				.andExpect(jsonPath("$.week.next.name").value("A Fri"));
		}
	}

	@Test
	void noNextWhenNothingPlanned() throws Exception {
		overview(client, "").andExpect(jsonPath("$.week.next").value(nullValue()));
	}

	@Test
	void exerciseLinesCappedAtThree() throws Exception {
		workout(coach, "Big", "2026-12-09", "PLANNED", 5);
		workout(coach, "Empty", "2026-12-09", "PLANNED", 0);
		overview(client, "").andExpect(jsonPath("$.day.workouts[0].exercises", hasSize(3)))
			.andExpect(jsonPath("$.day.workouts[0].moreExercises").value(2))
			.andExpect(jsonPath("$.day.workouts[0].exercises[0].sets").value(2))
			.andExpect(jsonPath("$.day.workouts[0].exercises[0].reps").value(10))
			.andExpect(jsonPath("$.day.workouts[0].exercises[0].kg").value(50.0))
			.andExpect(jsonPath("$.day.workouts[1].exercises", empty()))
			.andExpect(jsonPath("$.day.workouts[1].moreExercises").value(0));
	}

	@Test
	void canActFalseForPausedClient() throws Exception {
		jdbc.update("UPDATE coach_client SET status = 'PAUSED' WHERE client_id = ?", client.getId());
		overview(client, "").andExpect(status().isOk()).andExpect(jsonPath("$.canAct").value(false));
	}

	// ---- weight

	@Test
	void weightIsLatestOnOrBeforeChosenDay() throws Exception {
		jdbc.update("INSERT INTO progress_measurement (client_id, recorded_by, measured_on, weight_kg) VALUES"
				+ " (?, ?, '2026-11-01', 84.0), (?, ?, '2026-12-08', 82.4)", client.getId(), client.getId(),
				client.getId(), client.getId());
		overview(client, "").andExpect(jsonPath("$.weight.kg").value(82.4))
			.andExpect(jsonPath("$.weight.measuredOn").value("2026-12-08"))
			.andExpect(jsonPath("$.weight.changeKg").value(-1.6))
			.andExpect(jsonPath("$.weight.comparedOn").value("2026-11-01"));
		overview(client, "?date=2026-12-07").andExpect(jsonPath("$.weight.kg").value(84.0))
			.andExpect(jsonPath("$.weight.changeKg").value(nullValue()));
		overview(client, "?date=2026-10-30").andExpect(jsonPath("$.weight").value(nullValue()));
	}

}
