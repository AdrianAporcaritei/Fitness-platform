package com.anafitlab.backend.auth;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.sql.Timestamp;
import java.time.Duration;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.client.entity.InviteStatus;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.TestFixtures;
import com.anafitlab.backend.support.TestSupportConfig;

class AccountDeletionWipeTest extends IntegrationTestBase {

	/** A Monday, as client plans and weekly reviews require. */
	private static final LocalDate MONDAY = LocalDate.of(2026, 1, 5);

	@Autowired
	MockMvc mockMvc;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	JdbcTemplate jdbc;

	/** The ids of the seeded rows, per table. */
	private static final class Rows {

		final Map<String, List<UUID>> byTable = new LinkedHashMap<>();

		UUID add(String table, UUID id) {
			byTable.computeIfAbsent(table, t -> new ArrayList<>()).add(id);
			return id;
		}

		UUID first(String table) {
			return byTable.get(table).getFirst();
		}

	}

	/** The coach's reusable content that client copies are made from. */
	private record Library(UUID food, UUID recipe, UUID recipeIngredient, UUID exercise, UUID workoutPlan,
			UUID mealPlan) {
	}

	@Test
	void wipesEverythingAboutTheClient() throws Exception {
		AppUser coach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach@x.test");
		AppUser formerCoach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "former@x.test");
		AppUser x = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "x@x.test");
		AppUser y = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "y@x.test");

		Rows coachRows = new Rows();
		Library library = seedLibrary(coachRows, coach);
		Rows xRows = seedClient(x, coach, formerCoach, library);
		Rows yRows = seedClient(y, coach, formerCoach, library);
		for (var entry : Map.of(x, xRows, y, yRows).entrySet()) {
			// Recorded by the fixture
			jdbc.queryForList("SELECT id FROM user_consent WHERE user_id = ?", UUID.class, entry.getKey().getId())
				.forEach(id -> entry.getValue().add("user_consent", id));
		}
		assertThat(rowsReferencing(x.getId())).isNotEmpty();
		List<UUID> xAuditRows = xRows.byTable.get("audit_log");
		Map<String, Integer> before = tableCounts();

		mockMvc.perform(delete("/api/v1/me").header(HttpHeaders.AUTHORIZATION, fixtures.bearer(x))
				.contentType(MediaType.APPLICATION_JSON)
				.content("{\"password\":\"" + TestFixtures.PASSWORD + "\"}"))
			.andExpect(status().isNoContent());

		assertThat(rowsReferencing(x.getId())).as("columns still holding the deleted client's id").isEmpty();

		xRows.byTable.forEach((table, ids) -> {
			if (!table.equals("audit_log")) {
				assertThat(existing(table, ids)).as("deleted client's rows left in %s", table).isEmpty();
			}
		});
		assertThat(existing("audit_log", xAuditRows)).containsExactlyInAnyOrderElementsOf(xAuditRows);
		for (UUID id : xAuditRows) {
			assertThat(jdbc.queryForObject("""
					SELECT (actor_user_id IS NULL OR actor_user_id <> ?)
					   AND (subject_user_id IS NULL OR subject_user_id <> ?) AND ip_address IS NULL
					FROM audit_log WHERE id = ?""", Boolean.class, x.getId(), x.getId(), id)).isTrue();
		}

		for (Rows kept : List.of(coachRows, yRows)) {
			kept.byTable.forEach((table, ids) -> assertThat(existing(table, ids)).as("rows kept in %s", table)
				.containsExactlyInAnyOrderElementsOf(ids));
		}
		// Nothing beyond the client's own rows disappeared from any table.
		Map<String, Integer> expected = new LinkedHashMap<>(before);
		xRows.byTable.forEach((table, ids) -> {
			if (!table.equals("audit_log")) {
				expected.merge(table, -ids.size(), Integer::sum);
			}
		});
		expected.merge("app_user", -1, Integer::sum);
		assertThat(tableCounts()).isEqualTo(expected);
	}

	// --- assertions -------------------------------------------------------

	/** "table.column" -> number of rows holding the id, over every uuid column in the schema. */
	private Map<String, Integer> rowsReferencing(UUID id) {
		Map<String, Integer> found = new LinkedHashMap<>();
		jdbc.query("""
				SELECT table_name, column_name FROM information_schema.columns
				WHERE table_schema = 'public' AND data_type = 'uuid' AND NOT (table_name = 'app_user' AND column_name = 'id')
				ORDER BY 1, 2""", rs -> {
			String table = rs.getString("table_name");
			String column = rs.getString("column_name");
			int count = jdbc.queryForObject("SELECT count(*) FROM " + table + " WHERE " + column + " = ?",
					Integer.class, id);
			if (count > 0) {
				found.put(table + "." + column, count);
			}
		});
		return found;
	}

	private List<UUID> existing(String table, List<UUID> ids) {
		String key = table.equals("client_profile") ? "user_id" : "id";
		return ids.stream()
			.filter(id -> jdbc.queryForObject("SELECT count(*) FROM " + table + " WHERE " + key + " = ?",
					Integer.class, id) > 0)
			.toList();
	}

	private Map<String, Integer> tableCounts() {
		Map<String, Integer> counts = new LinkedHashMap<>();
		for (String table : jdbc.queryForList("""
				SELECT table_name FROM information_schema.tables
				WHERE table_schema = 'public' AND table_type = 'BASE TABLE' ORDER BY 1""", String.class)) {
			counts.put(table, jdbc.queryForObject("SELECT count(*) FROM " + table, Integer.class));
		}
		return counts;
	}

	// --- seeding ----------------------------------------------------------

	/** Inserts a row with a new id and remembers it. */
	private UUID insert(Rows rows, String table, String columns, Object... values) {
		UUID id = UUID.randomUUID();
		Object[] args = new Object[values.length + 1];
		args[0] = id;
		System.arraycopy(values, 0, args, 1, values.length);
		jdbc.update("INSERT INTO " + table + " (id, " + columns + ") VALUES (?" + ", ?".repeat(values.length) + ")",
				args);
		return rows.add(table, id);
	}

	private Library seedLibrary(Rows rows, AppUser coach) {
		UUID food = food(rows, "COACH", coach.getId());
		UUID recipe = insert(rows, "recipe",
				"owner_id, title, language, servings, visibility, kcal, protein_g, carbs_g, fat_g, fibre_g",
				coach.getId(), "Porridge", "en", 1, "SHARED_WITH_CLIENTS", 100, 10, 10, 2, 1);
		UUID ingredient = insert(rows, "recipe_ingredient",
				"recipe_id, food_id, quantity_g, position, kcal, protein_g, carbs_g, fat_g, fibre_g", recipe, food,
				100, 1, 100, 10, 10, 2, 1);
		UUID exercise = insert(rows, "exercise", "name, primary_muscle_group, owner_id", "Coach squat",
				"QUADRICEPS", coach.getId());

		UUID libraryWorkout = insert(rows, "workout", "coach_id, name", coach.getId(), "Library");
		workoutContent(rows, libraryWorkout, exercise, false);

		UUID workoutPlan = insert(rows, "workout_plan", "coach_id, name", coach.getId(), "Plan template");
		UUID templateWorkout = insert(rows, "workout", "coach_id, name, workout_plan_id, day_index", coach.getId(),
				"Template day", workoutPlan, 0);
		workoutContent(rows, templateWorkout, exercise, false);

		UUID mealPlan = insert(rows, "meal_plan", "coach_id, name, cycle_days", coach.getId(), "Meal template", 1);
		UUID day = insert(rows, "meal_plan_day", "meal_plan_id, day_index", mealPlan, 0);
		UUID meal = insert(rows, "meal", "meal_plan_day_id, meal_type, position", day, "BREAKFAST", 1);
		foodItem(rows, meal, 1, food, null);
		UUID recipeItem = recipeItem(rows, meal, 2, recipe, null);
		itemIngredient(rows, recipeItem, 1, food, ingredient, null);

		return new Library(food, recipe, ingredient, exercise, workoutPlan, mealPlan);
	}

	private Rows seedClient(AppUser client, AppUser coach, AppUser formerCoach, Library library) throws Exception {
		Rows rows = new Rows();
		profileAndProgress(rows, client, coach);
		UUID ownFood = food(rows, "CLIENT", client.getId());
		nutrition(rows, client, coach, library, ownFood);
		training(rows, client, coach, library);
		reviewsAndChat(rows, client, coach, formerCoach);
		accountRows(rows, client, coach);
		return rows;
	}

	private UUID food(Rows rows, String source, UUID owner) {
		return insert(rows, "food", "name, kcal_100g, protein_100g, carbs_100g, fat_100g, source, owner_id", "Oats",
				100, 10, 10, 2, source, owner);
	}

	private void profileAndProgress(Rows rows, AppUser client, AppUser coach) {
		UUID id = client.getId();
		jdbc.update("""
				INSERT INTO client_profile (user_id, birth_date, sex, height_cm, activity_level)
				VALUES (?, DATE '1990-01-01', 'FEMALE', 170, 'MODERATE')""", id);
		rows.add("client_profile", id);
		insert(rows, "medical_info", "client_id, type, description, created_by", id, "INJURY", "Knee", id);
		insert(rows, "goal", "client_id, type, set_by", id, "MAINTENANCE", coach.getId());
		insert(rows, "progress_measurement", "client_id, measured_on, weight_kg, recorded_by", id, MONDAY, 70, id);
		insert(rows, "progress_measurement", "client_id, measured_on, weight_kg, recorded_by", id,
				MONDAY.plusDays(1), 70, coach.getId());
	}

	private void nutrition(Rows rows, AppUser client, AppUser coach, Library library, UUID ownFood) {
		UUID id = client.getId();
		UUID target = insert(rows, "nutrition_target",
				"client_id, valid_from, kcal, protein_g, carbs_g, fat_g, origin, set_by", id, MONDAY, 2000, 150, 200,
				60, "CALCULATED", coach.getId());
		jdbc.update("""
				INSERT INTO calculation (id, nutrition_target_id, formula, inputs, bmr, tdee, goal_adjustment_kcal,
				                         macro_split, calculated_at)
				VALUES (gen_random_uuid(), ?, 'MIFFLIN_ST_JEOR', '{}', 1400, 2000, 0, '{}', now())""", target);
		rows.add("calculation", jdbc.queryForObject("SELECT id FROM calculation WHERE nutrition_target_id = ?",
				UUID.class, target));

		UUID plan = insert(rows, "meal_plan",
				"coach_id, name, cycle_days, client_id, source_template_id, start_date, length_days, status",
				coach.getId(), "Meal plan", 1, id, library.mealPlan(), MONDAY, 7, "ACTIVE");
		UUID day = insert(rows, "meal_plan_day", "meal_plan_id, day_index", plan, 0);
		UUID meal = insert(rows, "meal", "meal_plan_day_id, meal_type, position", day, "BREAKFAST", 1);
		foodItem(rows, meal, 1, library.food(), null);
		foodItem(rows, meal, 2, ownFood, id);
		UUID recipeItem = recipeItem(rows, meal, 3, library.recipe(), id);
		itemIngredient(rows, recipeItem, 1, library.food(), library.recipeIngredient(), null);
		itemIngredient(rows, recipeItem, 2, ownFood, null, id);

		UUID diary = insert(rows, "food_diary", "client_id, date", id, MONDAY);
		insert(rows, "food_diary_entry",
				"diary_id, meal_type, position, kind, food_id, name, quantity_g, kcal, protein_g, carbs_g, fat_g, "
						+ "fibre_g, logged_at",
				diary, "SNACK", 1, "FOOD", ownFood, "Oats", 100, 100, 10, 10, 2, 1,
				Timestamp.from(TestSupportConfig.START));
	}

	private UUID foodItem(Rows rows, UUID meal, int position, UUID food, UUID modifiedBy) {
		return insert(rows, "meal_item",
				"meal_id, kind, position, food_id, quantity_g, kcal, protein_g, carbs_g, fat_g, fibre_g, modified_by",
				meal, "FOOD", position, food, 100, 100, 10, 10, 2, 1, modifiedBy);
	}

	private UUID recipeItem(Rows rows, UUID meal, int position, UUID recipe, UUID modifiedBy) {
		return insert(rows, "meal_item",
				"meal_id, kind, position, recipe_id, servings, kcal, protein_g, carbs_g, fat_g, fibre_g, modified_by",
				meal, "RECIPE", position, recipe, 1, 100, 10, 10, 2, 1, modifiedBy);
	}

	private void itemIngredient(Rows rows, UUID item, int position, UUID food, UUID recipeIngredient,
			UUID modifiedBy) {
		insert(rows, "meal_item_ingredient",
				"meal_item_id, food_id, source_recipe_ingredient_id, quantity_g, kcal, protein_g, carbs_g, fat_g, "
						+ "fibre_g, modified_by, position",
				item, food, recipeIngredient, 100, 100, 10, 10, 2, 1, modifiedBy, position);
	}

	private void training(Rows rows, AppUser client, AppUser coach, Library library) {
		UUID id = client.getId();
		UUID plan = insert(rows, "workout_plan", "coach_id, name, client_id, source_template_id, start_date, status",
				coach.getId(), "Client plan", id, library.workoutPlan(), MONDAY, "ACTIVE");

		String planWorkout = "coach_id, name, client_id, scheduled_date, workout_plan_id, day_index, status, started_at";
		UUID completed = insert(rows, "workout", planWorkout + ", completed_at", coach.getId(), "Done", id, MONDAY,
				plan, 0, "COMPLETED", Timestamp.from(TestSupportConfig.START),
				Timestamp.from(TestSupportConfig.START));
		workoutContent(rows, completed, library.exercise(), true);
		insert(rows, "feedback", "workout_id, client_id, coach_id, rating", completed, id, coach.getId(), 5);

		UUID started = insert(rows, "workout", planWorkout, coach.getId(), "Running", id, MONDAY.plusDays(1), plan, 1,
				"IN_PROGRESS", Timestamp.from(TestSupportConfig.START));
		workoutContent(rows, started, library.exercise(), false);

		UUID booking = insert(rows, "workout", "coach_id, name, client_id, scheduled_date", coach.getId(), "Booking",
				id, MONDAY.plusDays(2));
		workoutContent(rows, booking, library.exercise(), false);
	}

	private void workoutContent(Rows rows, UUID workout, UUID exercise, boolean done) {
		UUID workoutExercise = insert(rows, "workout_exercise", "workout_id, exercise_id, position", workout, exercise,
				1);
		UUID set = insert(rows, "workout_set", "workout_exercise_id, set_number, set_type, planned_reps",
				workoutExercise, 1, "WORKING", 10);
		if (done) {
			jdbc.update("UPDATE workout_set SET actual_reps = 10, completed_at = now() WHERE id = ?", set);
		}
	}

	private void reviewsAndChat(Rows rows, AppUser client, AppUser coach, AppUser formerCoach) {
		UUID id = client.getId();
		insert(rows, "weekly_review", "client_id, coach_id, week_start, rating, message", id, coach.getId(), MONDAY, 4,
				"Good week");
		insert(rows, "nutrition_day_review", "client_id, coach_id, day, verdict", id, coach.getId(), MONDAY,
				"ON_TRACK");
		insert(rows, "task", "client_id, coach_id, title, status", id, coach.getId(), "Book a blood test", "OPEN");
		insert(rows, "task", "client_id, coach_id, title, status", id, formerCoach.getId(), "Send photos", "CANCELLED");
		UUID ended = rows.add("coach_client", fixtures.link(formerCoach, client, RelationshipStatus.ENDED).getId());
		UUID active = rows.add("coach_client", fixtures.link(coach, client, RelationshipStatus.ACTIVE).getId());
		insert(rows, "message", "coach_client_id, sender_id, body", ended, id, "Bye");
		insert(rows, "message", "coach_client_id, sender_id, body", ended, formerCoach.getId(), "Take care");
		insert(rows, "message", "coach_client_id, sender_id, body", active, id, "Hi");
		insert(rows, "message", "coach_client_id, sender_id, body", active, coach.getId(), "Hello");
	}

	/** Tokens, the used invite and audit rows. */
	private void accountRows(Rows rows, AppUser client, AppUser coach) throws Exception {
		UUID id = client.getId();
		// A real login writes the refresh token and the audit row exactly as production does.
		mockMvc.perform(post("/api/v1/auth/login").contentType(MediaType.APPLICATION_JSON)
				.content("{\"email\":\"" + client.getEmail() + "\",\"password\":\"" + TestFixtures.PASSWORD + "\"}"))
			.andExpect(status().isOk());
		jdbc.queryForList("SELECT id FROM refresh_token WHERE user_id = ?", UUID.class, id)
			.forEach(token -> rows.add("refresh_token", token));
		jdbc.queryForList("SELECT id FROM audit_log WHERE actor_user_id = ?", UUID.class, id)
			.forEach(row -> rows.add("audit_log", row));
		insert(rows, "user_action_token", "user_id, purpose, token_hash, expires_at", id, "PASSWORD_RESET",
				UUID.randomUUID().toString(), Timestamp.from(TestSupportConfig.START.plus(Duration.ofDays(1))));

		UUID invite = fixtures.invite(coach, "Test CLIENT", client.getEmail(), InviteStatus.USED,
				TestSupportConfig.START.plus(Duration.ofDays(7))).getId();
		jdbc.update("UPDATE coach_invite SET used_by_client_id = ? WHERE id = ?", id, invite);
		rows.add("coach_invite", invite);

		// The coach's action on the client's data: the client is the subject only.
		UUID coachAction = insert(rows, "audit_log",
				"actor_user_id, action, entity_type, entity_id, subject_user_id, occurred_at", coach.getId(), "UPDATE",
				"goal", rows.first("goal"), id, Timestamp.from(TestSupportConfig.START));
		jdbc.update("UPDATE audit_log SET ip_address = '10.0.0.1' WHERE id = ?", coachAction);
	}

}
