package com.anafitlab.backend;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.util.UUID;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.jdbc.core.JdbcTemplate;

import com.anafitlab.backend.support.IntegrationTestBase;

class SchemaConstraintsTest extends IntegrationTestBase {

	@Autowired
	JdbcTemplate jdbc;

	private UUID insertUser(String email, String role) {
		UUID id = UUID.randomUUID();
		jdbc.update("""
				INSERT INTO app_user (id, email, password_hash, role, first_name, last_name, locale, timezone, status)
				VALUES (?, ?, 'hash', ?, 'A', 'B', 'en', 'Europe/Bucharest', 'ACTIVE')
				""", id, email, role);
		return id;
	}

	private void insertLink(UUID coach, UUID client, String status) {
		jdbc.update("INSERT INTO coach_client (coach_id, client_id, status) VALUES (?, ?, ?)", coach, client, status);
	}

	private void insertInvite(UUID coach, String codeHash) {
		jdbc.update("""
				INSERT INTO coach_invite (coach_id, code_hash, status, expires_at)
				VALUES (?, ?, 'PENDING', now() + interval '7 days')
				""", coach, codeHash);
	}

	@Test
	void rejectsUppercaseEmail() {
		assertThatThrownBy(() -> insertUser("Ana@x.ro", "CLIENT")).isInstanceOf(DataIntegrityViolationException.class);
	}

	@Test
	void rejectsUppercaseInviteEmail() {
		UUID coach = insertUser("coach@x.ro", "COACH");
		assertThatThrownBy(() -> jdbc.update("""
				INSERT INTO coach_invite (coach_id, code_hash, label, email, status, expires_at)
				VALUES (?, 'h', 'Ana', 'Ana@x.ro', 'PENDING', now() + interval '7 days')
				""", coach)).isInstanceOf(DataIntegrityViolationException.class);
	}

	@Test
	void rejectsDuplicateEmail() {
		insertUser("ana@x.ro", "CLIENT");
		assertThatThrownBy(() -> insertUser("ana@x.ro", "COACH")).isInstanceOf(DataIntegrityViolationException.class);
	}

	@Test
	void allowsOnlyOneCurrentCoachPerClient() {
		UUID coach1 = insertUser("c1@x.ro", "COACH");
		UUID coach2 = insertUser("c2@x.ro", "COACH");
		UUID client = insertUser("cl@x.ro", "CLIENT");
		insertLink(coach1, client, "ENDED");
		insertLink(coach1, client, "ACTIVE");
		assertThatThrownBy(() -> insertLink(coach2, client, "ACTIVE")).isInstanceOf(DataIntegrityViolationException.class);
		assertThatThrownBy(() -> insertLink(coach2, client, "PAUSED")).isInstanceOf(DataIntegrityViolationException.class);
	}

	@Test
	void rejectsInvitedStatus() {
		UUID coach = insertUser("c1@x.ro", "COACH");
		UUID client = insertUser("cl@x.ro", "CLIENT");
		assertThatThrownBy(() -> insertLink(coach, client, "INVITED")).isInstanceOf(DataIntegrityViolationException.class);
	}

	@Test
	void rejectsDuplicateInviteCodeHash() {
		UUID coach = insertUser("c1@x.ro", "COACH");
		insertInvite(coach, "abc");
		assertThatThrownBy(() -> insertInvite(coach, "abc")).isInstanceOf(DataIntegrityViolationException.class);
	}

	@Test
	void deletingUserCascadesTokensAndNullsInviteUsage() {
		UUID coach = insertUser("c1@x.ro", "COACH");
		UUID client = insertUser("cl@x.ro", "CLIENT");
		insertInvite(coach, "abc");
		jdbc.update("UPDATE coach_invite SET status = 'USED', used_by_client_id = ?", client);
		jdbc.update("""
				INSERT INTO refresh_token (user_id, token_hash, family_id, expires_at)
				VALUES (?, 'rt', ?, now() + interval '30 days')
				""", client, UUID.randomUUID());
		jdbc.update("""
				INSERT INTO user_action_token (user_id, purpose, token_hash, expires_at)
				VALUES (?, 'PASSWORD_RESET', 'at', now() + interval '1 hour')
				""", client);

		jdbc.update("DELETE FROM app_user WHERE id = ?", client);

		assertThat(jdbc.queryForObject("SELECT count(*) FROM refresh_token", Integer.class)).isZero();
		assertThat(jdbc.queryForObject("SELECT count(*) FROM user_action_token", Integer.class)).isZero();
		assertThat(jdbc.queryForObject("SELECT used_by_client_id FROM coach_invite", UUID.class)).isNull();
	}

	private void insertActionToken(UUID user, String purpose, String newEmail) {
		jdbc.update("""
				INSERT INTO user_action_token (user_id, purpose, token_hash, new_email, expires_at)
				VALUES (?, ?, ?, ?, now() + interval '1 hour')
				""", user, purpose, UUID.randomUUID().toString(), newEmail);
	}

	@Test
	void actionTokenHasANewEmailExactlyForAnEmailChange() {
		UUID user = insertUser("cl@x.ro", "CLIENT");
		insertActionToken(user, "EMAIL_CHANGE", "new@x.ro");
		insertActionToken(user, "PASSWORD_RESET", null);
		assertThatThrownBy(() -> insertActionToken(user, "EMAIL_CHANGE", null))
			.isInstanceOf(DataIntegrityViolationException.class)
			.hasMessageContaining("ck_user_action_token_new_email");
		assertThatThrownBy(() -> insertActionToken(user, "PASSWORD_RESET", "new@x.ro"))
			.isInstanceOf(DataIntegrityViolationException.class)
			.hasMessageContaining("ck_user_action_token_new_email");
		assertThatThrownBy(() -> insertActionToken(user, "EMAIL_CHANGE", "New@x.ro"))
			.isInstanceOf(DataIntegrityViolationException.class)
			.hasMessageContaining("ck_user_action_token_new_email_lower");
	}

	private void insertProfile(UUID client, String sex, String height) {
		jdbc.update("""
				INSERT INTO client_profile (user_id, birth_date, sex, height_cm, activity_level)
				VALUES (?, DATE '1990-01-01', ?, ?::numeric, 'MODERATE')
				""", client, sex, height);
	}

	private void insertGoal(UUID client, UUID setBy, String type, String description, String start, String unit,
			String status, String closedAt) {
		jdbc.update("""
				INSERT INTO goal (client_id, type, description, start_value, target_value, unit, status, set_by, closed_at)
				VALUES (?, ?, ?, ?::numeric, ?::numeric, ?, ?, ?, ?::timestamptz)
				""", client, type, description, start, start, unit, status, setBy, closedAt);
	}

	@Test
	void rejectsCustomGoalWithoutDescription() {
		UUID client = insertUser("cl@x.ro", "CLIENT");
		assertThatThrownBy(() -> insertGoal(client, client, "CUSTOM", null, null, null, "ACTIVE", null))
				.isInstanceOf(DataIntegrityViolationException.class);
	}

	@Test
	void rejectsGoalWithValuesButNoUnit() {
		UUID client = insertUser("cl@x.ro", "CLIENT");
		assertThatThrownBy(() -> insertGoal(client, client, "WEIGHT_LOSS", null, "80", null, "ACTIVE", null))
				.isInstanceOf(DataIntegrityViolationException.class);
	}

	@Test
	void rejectsClosedGoalWithoutClosedAt() {
		UUID client = insertUser("cl@x.ro", "CLIENT");
		assertThatThrownBy(() -> insertGoal(client, client, "MAINTENANCE", null, null, null, "ACHIEVED", null))
				.isInstanceOf(DataIntegrityViolationException.class);
	}

	@Test
	void rejectsActiveGoalWithClosedAt() {
		UUID client = insertUser("cl@x.ro", "CLIENT");
		assertThatThrownBy(() -> insertGoal(client, client, "MAINTENANCE", null, null, null, "ACTIVE",
				"2026-01-01T00:00:00Z")).isInstanceOf(DataIntegrityViolationException.class);
	}

	@Test
	void rejectsHeightOutOfRange() {
		UUID client = insertUser("cl@x.ro", "CLIENT");
		assertThatThrownBy(() -> insertProfile(client, "MALE", "99.9")).isInstanceOf(DataIntegrityViolationException.class);
		assertThatThrownBy(() -> insertProfile(client, "MALE", "250.1")).isInstanceOf(DataIntegrityViolationException.class);
	}

	@Test
	void rejectsUnknownSex() {
		UUID client = insertUser("cl@x.ro", "CLIENT");
		assertThatThrownBy(() -> insertProfile(client, "OTHER", "170.0")).isInstanceOf(DataIntegrityViolationException.class);
	}

	@Test
	void deletingClientDeletesProfileNotesAndGoals() {
		UUID client = insertUser("cl@x.ro", "CLIENT");
		insertProfile(client, "FEMALE", "170.0");
		jdbc.update("INSERT INTO medical_info (client_id, type, description) VALUES (?, 'INJURY', 'knee')", client);
		insertGoal(client, client, "WEIGHT_LOSS", null, "80", "KG", "ACTIVE", null);

		jdbc.update("DELETE FROM app_user WHERE id = ?", client);

		assertThat(jdbc.queryForObject("SELECT count(*) FROM client_profile", Integer.class)).isZero();
		assertThat(jdbc.queryForObject("SELECT count(*) FROM medical_info", Integer.class)).isZero();
		assertThat(jdbc.queryForObject("SELECT count(*) FROM goal", Integer.class)).isZero();
	}

	@Test
	void deletingAuthorKeepsEntryWithNullAuthor() {
		UUID coach = insertUser("c1@x.ro", "COACH");
		UUID client = insertUser("cl@x.ro", "CLIENT");
		jdbc.update("INSERT INTO medical_info (client_id, type, description, created_by) VALUES (?, 'INJURY', 'knee', ?)",
				client, coach);
		insertGoal(client, coach, "WEIGHT_LOSS", null, "80", "KG", "ACTIVE", null);

		jdbc.update("DELETE FROM app_user WHERE id = ?", coach);

		assertThat(jdbc.queryForObject("SELECT count(*) FROM medical_info", Integer.class)).isEqualTo(1);
		assertThat(jdbc.queryForObject("SELECT count(*) FROM goal", Integer.class)).isEqualTo(1);
		assertThat(jdbc.queryForObject("SELECT created_by FROM medical_info", UUID.class)).isNull();
		assertThat(jdbc.queryForObject("SELECT set_by FROM goal", UUID.class)).isNull();
	}

	private void insertMeasurement(UUID client, UUID author, String weight, String bodyFat, String waist, String notes) {
		jdbc.update("""
				INSERT INTO progress_measurement (client_id, measured_on, weight_kg, body_fat_pct, waist_cm, notes, recorded_by)
				VALUES (?, DATE '2026-11-03', ?::numeric, ?::numeric, ?::numeric, ?, ?)
				""", client, weight, bodyFat, waist, notes, author);
	}

	@Test
	void measurementNeedsAValue() {
		UUID client = insertUser("cl@x.ro", "CLIENT");
		assertThatThrownBy(() -> insertMeasurement(client, client, null, null, null, "only a note"))
				.isInstanceOf(DataIntegrityViolationException.class).hasMessageContaining("ck_measurement_has_value");
	}

	@Test
	void measurementRanges() {
		UUID client = insertUser("cl@x.ro", "CLIENT");
		assertThatThrownBy(() -> insertMeasurement(client, client, "19.99", null, null, null))
				.hasMessageContaining("ck_measurement_weight");
		assertThatThrownBy(() -> insertMeasurement(client, client, "400.01", null, null, null))
				.hasMessageContaining("ck_measurement_weight");
		assertThatThrownBy(() -> insertMeasurement(client, client, null, "1.9", null, null))
				.hasMessageContaining("ck_measurement_body_fat");
		assertThatThrownBy(() -> insertMeasurement(client, client, null, "70.1", null, null))
				.hasMessageContaining("ck_measurement_body_fat");
		assertThatThrownBy(() -> insertMeasurement(client, client, null, null, "9.9", null))
				.hasMessageContaining("ck_measurement_waist");
		assertThatThrownBy(() -> insertMeasurement(client, client, null, null, "300.1", null))
				.hasMessageContaining("ck_measurement_waist");
		insertMeasurement(client, client, "20", null, null, null);
		insertMeasurement(client, client, "400", null, null, null);
		insertMeasurement(client, client, null, "2", null, null);
		insertMeasurement(client, client, null, "70", null, null);
		insertMeasurement(client, client, null, null, "10", null);
		insertMeasurement(client, client, null, null, "300", null);
		assertThat(jdbc.queryForObject("SELECT count(*) FROM progress_measurement", Integer.class)).isEqualTo(6);
	}

	private void insertComposition(UUID client, String fatKg, String musclePct, String muscleKg) {
		jdbc.update("""
				INSERT INTO progress_measurement (client_id, measured_on, fat_mass_kg, muscle_mass_pct, muscle_mass_kg, recorded_by)
				VALUES (?, DATE '2026-11-03', ?::numeric, ?::numeric, ?::numeric, ?)
				""", client, fatKg, musclePct, muscleKg, client);
	}

	@Test
	void bodyCompositionRanges() {
		UUID client = insertUser("cl@x.ro", "CLIENT");
		assertThatThrownBy(() -> insertComposition(client, "0.9", null, null))
				.hasMessageContaining("ck_measurement_fat_mass");
		assertThatThrownBy(() -> insertComposition(client, "300.1", null, null))
				.hasMessageContaining("ck_measurement_fat_mass");
		assertThatThrownBy(() -> insertComposition(client, null, "9.9", null))
				.hasMessageContaining("ck_measurement_muscle_pct");
		assertThatThrownBy(() -> insertComposition(client, null, "90.1", null))
				.hasMessageContaining("ck_measurement_muscle_pct");
		assertThatThrownBy(() -> insertComposition(client, null, null, "4.9"))
				.hasMessageContaining("ck_measurement_muscle_mass");
		assertThatThrownBy(() -> insertComposition(client, null, null, "250.1"))
				.hasMessageContaining("ck_measurement_muscle_mass");
		insertComposition(client, "1", null, null);
		insertComposition(client, "300", null, null);
		insertComposition(client, null, "10", null);
		insertComposition(client, null, "90", null);
		insertComposition(client, null, null, "5");
		insertComposition(client, null, null, "250");
		assertThat(jdbc.queryForObject("SELECT count(*) FROM progress_measurement", Integer.class)).isEqualTo(6);
	}

	@Test
	void measurementCascadesWithClient() {
		UUID client = insertUser("cl@x.ro", "CLIENT");
		insertMeasurement(client, client, "72.4", null, null, null);

		jdbc.update("DELETE FROM app_user WHERE id = ?", client);

		assertThat(jdbc.queryForObject("SELECT count(*) FROM progress_measurement", Integer.class)).isZero();
	}

	@Test
	void measurementAuthorSetNull() {
		UUID coach = insertUser("c1@x.ro", "COACH");
		UUID client = insertUser("cl@x.ro", "CLIENT");
		insertMeasurement(client, coach, "72.4", null, null, null);

		jdbc.update("DELETE FROM app_user WHERE id = ?", coach);

		assertThat(jdbc.queryForObject("SELECT count(*) FROM progress_measurement", Integer.class)).isEqualTo(1);
		assertThat(jdbc.queryForObject("SELECT recorded_by FROM progress_measurement", UUID.class)).isNull();
	}

	@Test
	void auditLogRejectsUnknownAction() {
		assertThatThrownBy(() -> insertAudit("EXPORT", "goal")).isInstanceOf(DataIntegrityViolationException.class)
			.hasMessageContaining("ck_audit_action");
	}

	@Test
	void auditLogRejectsUnknownEntityType() {
		assertThatThrownBy(() -> insertAudit("CREATE", "workout")).isInstanceOf(DataIntegrityViolationException.class)
			.hasMessageContaining("ck_audit_entity_type");
	}

	private void insertAudit(String action, String entityType) {
		jdbc.update("INSERT INTO audit_log (action, entity_type, occurred_at) VALUES (?, ?, now())", action,
				entityType);
	}

	private void insertExercise(String primary, String secondary, String equipment, UUID ownerId) {
		jdbc.update("""
				INSERT INTO exercise (name, primary_muscle_group, secondary_muscle_groups, equipment, owner_id)
				VALUES ('Test', ?, ?::varchar[], ?, ?)
				""", primary, secondary, equipment, ownerId);
	}

	@Test
	void rejectsUnknownPrimaryMuscleGroup() {
		assertThatThrownBy(() -> insertExercise("NECK", "{}", "BARBELL", null))
				.isInstanceOf(DataIntegrityViolationException.class);
	}

	@Test
	void rejectsUnknownSecondaryMuscleGroup() {
		assertThatThrownBy(() -> insertExercise("CHEST", "{NECK}", "BARBELL", null))
				.isInstanceOf(DataIntegrityViolationException.class);
	}

	@Test
	void rejectsSecondaryContainingPrimary() {
		assertThatThrownBy(() -> insertExercise("CHEST", "{CHEST}", "BARBELL", null))
				.isInstanceOf(DataIntegrityViolationException.class);
	}

	@Test
	void rejectsUnknownEquipment() {
		assertThatThrownBy(() -> insertExercise("CHEST", "{}", "ROWER", null))
				.isInstanceOf(DataIntegrityViolationException.class);
	}

	@Test
	void deletingCoachDeletesTheirExercises() {
		UUID coach = insertUser("coach@x.ro", "COACH");
		insertExercise("CHEST", "{}", "BARBELL", coach);

		jdbc.update("DELETE FROM app_user WHERE id = ?", coach);

		assertThat(jdbc.queryForObject("SELECT count(*) FROM exercise WHERE owner_id = ?", Integer.class, coach)).isZero();
		assertThat(jdbc.queryForObject("SELECT count(*) FROM exercise WHERE owner_id IS NULL", Integer.class)).isEqualTo(100);
	}

	@Test
	void seedHasOneHundredGlobalExercises() {
		assertThat(jdbc.queryForObject("SELECT count(*) FROM exercise WHERE owner_id IS NULL", Integer.class)).isEqualTo(100);
	}

	private static final UUID BENCH_PRESS = UUID.fromString("e0000000-0000-4000-8000-000000000001");

	private UUID insertWorkout(UUID coach) {
		UUID id = UUID.randomUUID();
		jdbc.update("INSERT INTO workout (id, coach_id, name) VALUES (?, ?, 'Push')", id, coach);
		return id;
	}

	private UUID insertWorkoutExercise(UUID workout, UUID exercise, int position) {
		UUID id = UUID.randomUUID();
		jdbc.update("INSERT INTO workout_exercise (id, workout_id, exercise_id, position) VALUES (?, ?, ?, ?)",
				id, workout, exercise, position);
		return id;
	}

	private void insertSet(UUID workoutExercise, int number, String type, int reps, String rpe) {
		jdbc.update("""
				INSERT INTO workout_set (workout_exercise_id, set_number, set_type, planned_reps, planned_rpe)
				VALUES (?, ?, ?, ?, ?::numeric)
				""", workoutExercise, number, type, reps, rpe);
	}

	private UUID workoutExerciseOnBench() {
		UUID coach = insertUser("coach@x.ro", "COACH");
		return insertWorkoutExercise(insertWorkout(coach), BENCH_PRESS, 1);
	}

	@Test
	void rejectsUnknownSetType() {
		UUID we = workoutExerciseOnBench();
		assertThatThrownBy(() -> insertSet(we, 1, "BURNOUT", 10, null)).isInstanceOf(DataIntegrityViolationException.class);
	}

	@Test
	void rejectsRepsOutOfRange() {
		UUID we = workoutExerciseOnBench();
		assertThatThrownBy(() -> insertSet(we, 1, "WORKING", 0, null)).isInstanceOf(DataIntegrityViolationException.class);
		assertThatThrownBy(() -> insertSet(we, 1, "WORKING", 101, null)).isInstanceOf(DataIntegrityViolationException.class);
	}

	@Test
	void rejectsRpeOffStep() {
		UUID we = workoutExerciseOnBench();
		assertThatThrownBy(() -> insertSet(we, 1, "WORKING", 10, "7.3")).isInstanceOf(DataIntegrityViolationException.class);
		insertSet(we, 1, "WORKING", 10, "7.5");
		assertThat(jdbc.queryForObject("SELECT count(*) FROM workout_set", Integer.class)).isEqualTo(1);
	}

	@Test
	void rejectsDuplicatePosition() {
		UUID coach = insertUser("coach@x.ro", "COACH");
		UUID workout = insertWorkout(coach);
		insertWorkoutExercise(workout, BENCH_PRESS, 1);
		assertThatThrownBy(() -> insertWorkoutExercise(workout, BENCH_PRESS, 1))
				.isInstanceOf(DataIntegrityViolationException.class);
	}

	@Test
	void rejectsDuplicateSetNumber() {
		UUID we = workoutExerciseOnBench();
		insertSet(we, 1, "WORKING", 10, null);
		assertThatThrownBy(() -> insertSet(we, 1, "WARMUP", 10, null)).isInstanceOf(DataIntegrityViolationException.class);
	}

	@Test
	void deletingWorkoutDeletesExercisesAndSets() {
		UUID coach = insertUser("coach@x.ro", "COACH");
		UUID workout = insertWorkout(coach);
		insertSet(insertWorkoutExercise(workout, BENCH_PRESS, 1), 1, "WORKING", 10, null);

		jdbc.update("DELETE FROM workout WHERE id = ?", workout);

		assertThat(jdbc.queryForObject("SELECT count(*) FROM workout_exercise", Integer.class)).isZero();
		assertThat(jdbc.queryForObject("SELECT count(*) FROM workout_set", Integer.class)).isZero();
	}

	@Test
	void deletingCoachWithWorkoutsUsingOwnExercisesSucceeds() {
		UUID coach = insertUser("coach@x.ro", "COACH");
		insertExercise("CHEST", "{}", "BARBELL", coach);
		UUID own = jdbc.queryForObject("SELECT id FROM exercise WHERE owner_id = ?", UUID.class, coach);
		insertWorkoutExercise(insertWorkout(coach), own, 1);

		jdbc.update("DELETE FROM app_user WHERE id = ?", coach);

		assertThat(jdbc.queryForObject("SELECT count(*) FROM workout", Integer.class)).isZero();
		assertThat(jdbc.queryForObject("SELECT count(*) FROM exercise WHERE owner_id = ?", Integer.class, coach)).isZero();
	}

	@Test
	void globalExerciseInUseCannotBeDeleted() {
		workoutExerciseOnBench();
		assertThatThrownBy(() -> jdbc.update("DELETE FROM exercise WHERE id = ?", BENCH_PRESS))
				.isInstanceOf(DataIntegrityViolationException.class);
	}

	private void insertBooking(UUID id, UUID coach, UUID client, String date, String status) {
		jdbc.update("""
				INSERT INTO workout (id, coach_id, name, client_id, scheduled_date, status)
				VALUES (?, ?, 'Booked', ?, ?::date, ?)
				""", id, coach, client, date, status);
	}

	@Test
	void workoutBookingNeedsClientAndDate() {
		UUID coach = insertUser("coach@x.ro", "COACH");
		UUID client = insertUser("client@x.ro", "CLIENT");
		assertThatThrownBy(() -> insertBooking(UUID.randomUUID(), coach, client, null, "PLANNED"))
				.isInstanceOf(DataIntegrityViolationException.class).hasMessageContaining("ck_workout_booking");
		assertThatThrownBy(() -> insertBooking(UUID.randomUUID(), coach, null, "2026-11-02", "PLANNED"))
				.isInstanceOf(DataIntegrityViolationException.class).hasMessageContaining("ck_workout_booking");
		insertBooking(UUID.randomUUID(), coach, client, "2026-11-02", "PLANNED");
		assertThatThrownBy(() -> insertBooking(UUID.randomUUID(), coach, client, "2026-11-02", "DONE"))
				.isInstanceOf(DataIntegrityViolationException.class).hasMessageContaining("ck_workout_status");
	}

	@Test
	void deletingClientDeletesBookings() {
		UUID coach = insertUser("coach@x.ro", "COACH");
		UUID client = insertUser("client@x.ro", "CLIENT");
		UUID library = insertWorkout(coach);
		UUID booking = UUID.randomUUID();
		insertBooking(booking, coach, client, "2026-11-02", "PLANNED");
		insertSet(insertWorkoutExercise(booking, BENCH_PRESS, 1), 1, "WORKING", 10, null);

		jdbc.update("DELETE FROM app_user WHERE id = ?", client);

		assertThat(jdbc.queryForObject("SELECT count(*) FROM workout WHERE id = ?", Integer.class, booking)).isZero();
		assertThat(jdbc.queryForObject("SELECT count(*) FROM workout_exercise WHERE workout_id = ?", Integer.class, booking)).isZero();
		assertThat(jdbc.queryForObject("SELECT count(*) FROM workout_set", Integer.class)).isZero();
		assertThat(jdbc.queryForObject("SELECT count(*) FROM workout WHERE id = ?", Integer.class, library)).isEqualTo(1);
	}

	@Test
	void workoutTimeRules() {
		UUID coach = insertUser("coach@x.ro", "COACH");
		UUID client = insertUser("client@x.ro", "CLIENT");
		String sql = "INSERT INTO workout (id, coach_id, name, client_id, scheduled_date, start_time, duration_minutes)"
				+ " VALUES (?, ?, 'T', ?, ?::date, ?::time, ?)";
		assertThatThrownBy(() -> jdbc.update(sql, UUID.randomUUID(), coach, client, "2026-11-02", "10:00", null))
				.isInstanceOf(DataIntegrityViolationException.class).hasMessageContaining("ck_workout_time");
		assertThatThrownBy(() -> jdbc.update("INSERT INTO workout (id, coach_id, name, start_time, duration_minutes)"
				+ " VALUES (?, ?, 'T', '10:00'::time, 60)", UUID.randomUUID(), coach))
				.isInstanceOf(DataIntegrityViolationException.class).hasMessageContaining("ck_workout_time_booking");
		assertThatThrownBy(() -> jdbc.update(sql, UUID.randomUUID(), coach, client, "2026-11-02", "10:00", 601))
				.isInstanceOf(DataIntegrityViolationException.class).hasMessageContaining("ck_workout_duration");
		jdbc.update(sql, UUID.randomUUID(), coach, client, "2026-11-02", "10:00", 60);
	}

	private UUID insertPlan(UUID coach, int weeks) {
		UUID id = UUID.randomUUID();
		jdbc.update("INSERT INTO workout_plan (id, coach_id, name, weeks) VALUES (?, ?, 'Plan', ?)", id, coach, weeks);
		return id;
	}

	private void insertPlanWorkout(UUID coach, UUID plan, Integer dayIndex) {
		jdbc.update("INSERT INTO workout (id, coach_id, name, workout_plan_id, day_index) VALUES (?, ?, 'Copy', ?, ?)",
				UUID.randomUUID(), coach, plan, dayIndex);
	}

	@Test
	void workoutPlanWeeksRange() {
		UUID coach = insertUser("coach@x.ro", "COACH");
		assertThatThrownBy(() -> insertPlan(coach, 0)).isInstanceOf(DataIntegrityViolationException.class)
				.hasMessageContaining("ck_workout_plan_weeks");
		assertThatThrownBy(() -> insertPlan(coach, 53)).isInstanceOf(DataIntegrityViolationException.class)
				.hasMessageContaining("ck_workout_plan_weeks");
		insertPlan(coach, 1);
		insertPlan(coach, 52);
	}

	@Test
	void planWorkoutNeedsDayAndViceVersa() {
		UUID coach = insertUser("coach@x.ro", "COACH");
		UUID plan = insertPlan(coach, 1);
		assertThatThrownBy(() -> insertPlanWorkout(coach, plan, null))
				.isInstanceOf(DataIntegrityViolationException.class).hasMessageContaining("ck_workout_plan_day");
		assertThatThrownBy(() -> insertPlanWorkout(coach, null, 3))
				.isInstanceOf(DataIntegrityViolationException.class).hasMessageContaining("ck_workout_plan_day");
	}

	@Test
	void dayIndexRange() {
		UUID coach = insertUser("coach@x.ro", "COACH");
		UUID plan = insertPlan(coach, 52);
		assertThatThrownBy(() -> insertPlanWorkout(coach, plan, 364))
				.isInstanceOf(DataIntegrityViolationException.class).hasMessageContaining("ck_workout_day_index");
		insertPlanWorkout(coach, plan, 363);
	}

	private void insertClientPlan(UUID coach, UUID client, String startDate, String status, String endedAt,
			UUID source) {
		jdbc.update("""
				INSERT INTO workout_plan (id, coach_id, name, weeks, client_id, start_date, status, ended_at,
				    source_template_id)
				VALUES (?, ?, 'Plan', 1, ?, ?::date, ?, ?::timestamptz, ?)
				""", UUID.randomUUID(), coach, client, startDate, status, endedAt, source);
	}

	@Test
	void clientPlanFieldsAllOrNothing() {
		UUID coach = insertUser("coach@x.ro", "COACH");
		UUID client = insertUser("client@x.ro", "CLIENT");
		assertThatThrownBy(() -> insertClientPlan(coach, client, null, "ACTIVE", null, null))
				.isInstanceOf(DataIntegrityViolationException.class)
				.hasMessageContaining("ck_workout_plan_client_fields");
		assertThatThrownBy(() -> insertClientPlan(coach, null, "2026-11-16", "ACTIVE", null, null))
				.isInstanceOf(DataIntegrityViolationException.class)
				.hasMessageContaining("ck_workout_plan_client_fields");
		assertThatThrownBy(() -> insertClientPlan(coach, client, "2026-11-16", null, null, null))
				.isInstanceOf(DataIntegrityViolationException.class)
				.hasMessageContaining("ck_workout_plan_client_fields");
		insertClientPlan(coach, client, "2026-11-16", "ACTIVE", null, null);
	}

	@Test
	void clientPlanStartsOnMonday() {
		UUID coach = insertUser("coach@x.ro", "COACH");
		UUID client = insertUser("client@x.ro", "CLIENT");
		assertThatThrownBy(() -> insertClientPlan(coach, client, "2026-11-17", "ACTIVE", null, null))
				.isInstanceOf(DataIntegrityViolationException.class)
				.hasMessageContaining("ck_workout_plan_start_monday");
		insertClientPlan(coach, client, "2026-11-16", "ACTIVE", null, null);
	}

	@Test
	void endedAtOnlyWhenEnded() {
		UUID coach = insertUser("coach@x.ro", "COACH");
		UUID client = insertUser("client@x.ro", "CLIENT");
		assertThatThrownBy(() -> insertClientPlan(coach, client, "2026-11-16", "ACTIVE", "2026-11-20T10:00:00Z", null))
				.isInstanceOf(DataIntegrityViolationException.class).hasMessageContaining("ck_workout_plan_ended_at");
		assertThatThrownBy(() -> insertClientPlan(coach, client, "2026-11-16", "ENDED", null, null))
				.isInstanceOf(DataIntegrityViolationException.class).hasMessageContaining("ck_workout_plan_ended_at");
		assertThatThrownBy(() -> jdbc.update(
				"INSERT INTO workout_plan (id, coach_id, name, weeks, ended_at) VALUES (?, ?, 'T', 1, now())",
				UUID.randomUUID(), coach)).isInstanceOf(DataIntegrityViolationException.class)
				.hasMessageContaining("ck_workout_plan_ended_at");
		insertClientPlan(coach, client, "2026-11-16", "ENDED", "2026-11-20T10:00:00Z", null);
	}

	@Test
	void sourceTemplateOnlyOnClientPlans() {
		UUID coach = insertUser("coach@x.ro", "COACH");
		UUID client = insertUser("client@x.ro", "CLIENT");
		UUID template = insertPlan(coach, 1);
		assertThatThrownBy(() -> jdbc.update(
				"INSERT INTO workout_plan (id, coach_id, name, weeks, source_template_id) VALUES (?, ?, 'T', 1, ?)",
				UUID.randomUUID(), coach, template)).isInstanceOf(DataIntegrityViolationException.class)
				.hasMessageContaining("ck_workout_plan_source_template");
		insertClientPlan(coach, client, "2026-11-16", "ACTIVE", null, template);
	}

	@Test
	void planWorkoutMayBeDated() {
		UUID coach = insertUser("coach@x.ro", "COACH");
		UUID client = insertUser("client@x.ro", "CLIENT");
		UUID plan = UUID.randomUUID();
		jdbc.update("""
				INSERT INTO workout_plan (id, coach_id, name, weeks, client_id, start_date, status)
				VALUES (?, ?, 'Plan', 1, ?, '2026-11-16'::date, 'ACTIVE')
				""", plan, coach, client);
		jdbc.update("""
				INSERT INTO workout (id, coach_id, name, client_id, scheduled_date, workout_plan_id, day_index)
				VALUES (?, ?, 'X', ?, '2026-11-16'::date, ?, 0)
				""", UUID.randomUUID(), coach, client, plan);
	}

	@Test
	void deletingPlanDeletesItsWorkouts() {
		UUID coach = insertUser("coach@x.ro", "COACH");
		UUID plan = insertPlan(coach, 1);
		insertPlanWorkout(coach, plan, 0);
		UUID library = insertWorkout(coach);

		jdbc.update("DELETE FROM workout_plan WHERE id = ?", plan);

		assertThat(jdbc.queryForObject("SELECT count(*) FROM workout WHERE workout_plan_id IS NOT NULL", Integer.class)).isZero();
		assertThat(jdbc.queryForObject("SELECT count(*) FROM workout WHERE id = ?", Integer.class, library)).isEqualTo(1);
	}

	@Test
	void deletingCoachDeletesPlansAndCopies() {
		UUID coach = insertUser("coach@x.ro", "COACH");
		insertExercise("CHEST", "{}", "BARBELL", coach);
		UUID own = jdbc.queryForObject("SELECT id FROM exercise WHERE owner_id = ?", UUID.class, coach);
		UUID plan = insertPlan(coach, 1);
		UUID copy = UUID.randomUUID();
		jdbc.update("INSERT INTO workout (id, coach_id, name, workout_plan_id, day_index) VALUES (?, ?, 'Copy', ?, 0)",
				copy, coach, plan);
		insertWorkoutExercise(copy, own, 1);

		jdbc.update("DELETE FROM app_user WHERE id = ?", coach);

		assertThat(jdbc.queryForObject("SELECT count(*) FROM workout_plan", Integer.class)).isZero();
		assertThat(jdbc.queryForObject("SELECT count(*) FROM workout", Integer.class)).isZero();
		assertThat(jdbc.queryForObject("SELECT count(*) FROM workout_exercise", Integer.class)).isZero();
	}

	private UUID insertBookingWithStatus(String status, String startedAt, String completedAt) {
		UUID coach = insertUser("coach" + UUID.randomUUID() + "@x.ro", "COACH");
		UUID client = insertUser("client" + UUID.randomUUID() + "@x.ro", "CLIENT");
		UUID id = UUID.randomUUID();
		jdbc.update("""
				INSERT INTO workout (id, coach_id, name, client_id, scheduled_date, status, started_at, completed_at)
				VALUES (?, ?, 'Booked', ?, '2026-11-16', ?, ?::timestamptz, ?::timestamptz)
				""", id, coach, client, status, startedAt, completedAt);
		return id;
	}

	private UUID insertSetOn(UUID workout) {
		UUID we = insertWorkoutExercise(workout, BENCH_PRESS, 1);
		insertSet(we, 1, "WORKING", 10, null);
		return jdbc.queryForObject("SELECT id FROM workout_set WHERE workout_exercise_id = ?", UUID.class, we);
	}

	@Test
	void rejectsStartedAtOnPlannedWorkout() {
		assertThatThrownBy(() -> insertBookingWithStatus("PLANNED", "2026-11-16T10:00:00Z", null))
				.isInstanceOf(DataIntegrityViolationException.class);
	}

	@Test
	void rejectsCompletedWorkoutWithoutCompletedAt() {
		assertThatThrownBy(() -> insertBookingWithStatus("COMPLETED", "2026-11-16T10:00:00Z", null))
				.isInstanceOf(DataIntegrityViolationException.class);
	}

	@Test
	void rejectsTickedSetWithoutActualReps() {
		UUID set = insertSetOn(insertBookingWithStatus("PLANNED", null, null));
		assertThatThrownBy(() -> jdbc.update("UPDATE workout_set SET completed_at = now() WHERE id = ?", set))
				.isInstanceOf(DataIntegrityViolationException.class);
	}

	@Test
	void rejectsActualValuesOnUntickedSet() {
		UUID set = insertSetOn(insertBookingWithStatus("PLANNED", null, null));
		assertThatThrownBy(() -> jdbc.update("UPDATE workout_set SET actual_reps = 8 WHERE id = ?", set))
				.isInstanceOf(DataIntegrityViolationException.class);
	}

	@Test
	void rejectsActualRpeOffHalfStep() {
		UUID set = insertSetOn(insertBookingWithStatus("PLANNED", null, null));
		assertThatThrownBy(() -> jdbc.update(
				"UPDATE workout_set SET actual_reps = 8, actual_rpe = 7.3, completed_at = now() WHERE id = ?", set))
				.isInstanceOf(DataIntegrityViolationException.class);
	}

	@Test
	void acceptsCompletedWorkoutWithTickedSet() {
		UUID workout = insertBookingWithStatus("COMPLETED", "2026-11-16T10:00:00Z", "2026-11-16T11:00:00Z");
		UUID set = insertSetOn(workout);
		jdbc.update("""
				UPDATE workout_set SET actual_reps = 8, actual_weight_kg = 60.5, actual_rpe = 7.5, completed_at = now()
				WHERE id = ?
				""", set);
		assertThat(jdbc.queryForObject("SELECT actual_reps FROM workout_set WHERE id = ?", Integer.class, set))
				.isEqualTo(8);
	}

	private void insertFeedback(UUID workout, int rating) {
		UUID coach = jdbc.queryForObject("SELECT coach_id FROM workout WHERE id = ?", UUID.class, workout);
		UUID client = jdbc.queryForObject("SELECT client_id FROM workout WHERE id = ?", UUID.class, workout);
		jdbc.update("INSERT INTO feedback (workout_id, client_id, coach_id, rating) VALUES (?, ?, ?, ?)",
				workout, client, coach, rating);
	}

	@Test
	void rejectsFeedbackRatingSix() {
		UUID workout = insertBookingWithStatus("COMPLETED", "2026-11-16T10:00:00Z", "2026-11-16T11:00:00Z");
		assertThatThrownBy(() -> insertFeedback(workout, 6)).isInstanceOf(DataIntegrityViolationException.class);
	}

	@Test
	void rejectsSecondFeedbackForWorkout() {
		UUID workout = insertBookingWithStatus("COMPLETED", "2026-11-16T10:00:00Z", "2026-11-16T11:00:00Z");
		insertFeedback(workout, 4);
		assertThatThrownBy(() -> insertFeedback(workout, 5)).isInstanceOf(DataIntegrityViolationException.class);
	}

	private void insertFood(String kcal, String protein, String carbs, String fat, String fibre, String portionName,
			String portionG, String source, UUID owner, boolean deleted) {
		jdbc.update("""
				INSERT INTO food (name, kcal_100g, protein_100g, carbs_100g, fat_100g, fibre_100g, portion_name, portion_g,
				                  source, owner_id, deleted_at)
				VALUES ('Oats', ?::numeric, ?::numeric, ?::numeric, ?::numeric, ?::numeric, ?, ?::numeric, ?, ?,
				        CASE WHEN ? THEN now() END)
				""", kcal, protein, carbs, fat, fibre, portionName, portionG, source, owner, deleted);
	}

	private void insertSystemFood(String kcal, String protein, String fibre, String portionG) {
		insertFood(kcal, protein, "0", "0", fibre, portionG == null ? null : "p", portionG, "SYSTEM", null, false);
	}

	@Test
	void foodRanges() {
		assertThatThrownBy(() -> insertSystemFood("-0.1", "0", null, null)).hasMessageContaining("ck_food_kcal");
		assertThatThrownBy(() -> insertSystemFood("900.1", "0", null, null)).hasMessageContaining("ck_food_kcal");
		assertThatThrownBy(() -> insertSystemFood("0", "100.1", null, null)).hasMessageContaining("ck_food_macros");
		assertThatThrownBy(() -> insertSystemFood("0", "0", "100.1", null)).hasMessageContaining("ck_food_fibre");
		assertThatThrownBy(() -> insertSystemFood("0", "0", null, "0.9")).hasMessageContaining("ck_food_portion_g");
		assertThatThrownBy(() -> insertSystemFood("0", "0", null, "2000.1")).hasMessageContaining("ck_food_portion_g");
		insertSystemFood("0", "0", "0", "1");
		insertSystemFood("900", "100", "100", "2000");
	}

	@Test
	void foodMacrosSumAtMost100() {
		assertThatThrownBy(() -> insertFood("100", "60", "30", "15", null, null, null, "SYSTEM", null, false))
				.hasMessageContaining("ck_food_macros");
		insertFood("100", "50", "30", "20", null, null, null, "SYSTEM", null, false);
	}

	@Test
	void foodPortionBothOrNeither() {
		assertThatThrownBy(() -> insertFood("1", "0", "0", "0", null, "cup", null, "SYSTEM", null, false))
				.hasMessageContaining("ck_food_portion");
		assertThatThrownBy(() -> insertFood("1", "0", "0", "0", null, null, "50", "SYSTEM", null, false))
				.hasMessageContaining("ck_food_portion");
	}

	@Test
	void foodOwnerMatchesSource() {
		UUID coach = insertUser("c1@x.ro", "COACH");
		assertThatThrownBy(() -> insertFood("1", "0", "0", "0", null, null, null, "COACH", null, false))
				.hasMessageContaining("ck_food_owner");
		assertThatThrownBy(() -> insertFood("1", "0", "0", "0", null, null, null, "SYSTEM", coach, false))
				.hasMessageContaining("ck_food_owner");
		insertFood("1", "0", "0", "0", null, null, null, "COACH", coach, false);
	}

	@Test
	void clientFoodNeverSoftDeleted() {
		UUID client = insertUser("cl@x.ro", "CLIENT");
		assertThatThrownBy(() -> insertFood("1", "0", "0", "0", null, null, null, "CLIENT", client, true))
				.hasMessageContaining("ck_food_client_hard_delete");
	}

	@Test
	void foodCascadesWithOwner() {
		UUID coach = insertUser("c1@x.ro", "COACH");
		insertFood("1", "0", "0", "0", null, null, null, "COACH", coach, false);
		jdbc.update("DELETE FROM app_user WHERE id = ?", coach);
		assertThat(jdbc.queryForObject("SELECT count(*) FROM food WHERE owner_id = ?", Integer.class, coach)).isZero();
	}

	private UUID insertSystemFoodRow() {
		return jdbc.queryForObject("""
				INSERT INTO food (name, kcal_100g, protein_100g, carbs_100g, fat_100g, source)
				VALUES ('Oats', 1, 0, 0, 0, 'SYSTEM') RETURNING id
				""", UUID.class);
	}

	@Test
	void foodTranslationLocaleCheck() {
		UUID food = insertSystemFoodRow();
		assertThatThrownBy(() -> jdbc.update(
				"INSERT INTO food_translation (food_id, locale, name) VALUES (?, 'de', 'Hafer')", food))
				.isInstanceOf(DataIntegrityViolationException.class);
	}

	@Test
	void foodTranslationPrimaryKey() {
		UUID food = insertSystemFoodRow();
		jdbc.update("INSERT INTO food_translation (food_id, locale, name) VALUES (?, 'ro', 'Ovaz')", food);
		assertThatThrownBy(() -> jdbc.update(
				"INSERT INTO food_translation (food_id, locale, name) VALUES (?, 'ro', 'Ovaz 2')", food))
				.isInstanceOf(DataIntegrityViolationException.class);
	}

	@Test
	void foodTranslationCascades() {
		UUID food = insertSystemFoodRow();
		jdbc.update("INSERT INTO food_translation (food_id, locale, name) VALUES (?, 'ro', 'Ovaz')", food);
		jdbc.update("DELETE FROM food WHERE id = ?", food);
		assertThat(jdbc.queryForObject("SELECT count(*) FROM food_translation WHERE food_id = ?", Integer.class, food))
				.isZero();
	}

	private UUID insertRecipe(UUID owner, String servings, String prep, String language, String visibility) {
		return jdbc.queryForObject("""
				INSERT INTO recipe (owner_id, title, language, servings, prep_minutes, visibility,
				                    kcal, protein_g, carbs_g, fat_g, fibre_g)
				VALUES (?, 'Pasta', ?, ?::int, ?::int, ?, 0, 0, 0, 0, 0) RETURNING id
				""", UUID.class, owner, language, servings, prep, visibility);
	}

	private void insertIngredient(UUID recipe, UUID food, String quantity, String portionCount) {
		jdbc.update("""
				INSERT INTO recipe_ingredient (recipe_id, food_id, quantity_g, portion_count, position,
				                               kcal, protein_g, carbs_g, fat_g, fibre_g)
				VALUES (?, ?, ?::numeric, ?::numeric, 1, 0, 0, 0, 0, 0)
				""", recipe, food, quantity, portionCount);
	}

	private UUID insertOwnFood(UUID owner) {
		return jdbc.queryForObject("""
				INSERT INTO food (name, kcal_100g, protein_100g, carbs_100g, fat_100g, source, owner_id)
				VALUES ('Mine', 1, 0, 0, 0, 'COACH', ?) RETURNING id
				""", UUID.class, owner);
	}

	private UUID anyLibraryFood() {
		return jdbc.queryForObject("SELECT id FROM food WHERE source = 'SYSTEM' LIMIT 1", UUID.class);
	}

	@Test
	void recipeRanges() {
		UUID coach = insertUser("c1@x.ro", "COACH");
		assertThatThrownBy(() -> insertRecipe(coach, "0", null, "en", "PRIVATE"))
				.hasMessageContaining("ck_recipe_servings");
		assertThatThrownBy(() -> insertRecipe(coach, "51", null, "en", "PRIVATE"))
				.hasMessageContaining("ck_recipe_servings");
		assertThatThrownBy(() -> insertRecipe(coach, "1", "1441", "en", "PRIVATE"))
				.hasMessageContaining("ck_recipe_minutes");
		assertThatThrownBy(() -> insertRecipe(coach, "1", null, "de", "PRIVATE"))
				.hasMessageContaining("ck_recipe_language");
		assertThatThrownBy(() -> insertRecipe(coach, "1", null, "en", "PUBLIC"))
				.hasMessageContaining("ck_recipe_visibility");
		insertRecipe(coach, "50", "1440", "ro", "SHARED_WITH_CLIENTS");
	}

	@Test
	void recipeIngredientRanges() {
		UUID coach = insertUser("c1@x.ro", "COACH");
		UUID recipe = insertRecipe(coach, "1", null, "en", "PRIVATE");
		UUID food = anyLibraryFood();
		assertThatThrownBy(() -> insertIngredient(recipe, food, "0.9", null))
				.hasMessageContaining("ck_recipe_ingredient_quantity");
		assertThatThrownBy(() -> insertIngredient(recipe, food, "5000.1", null))
				.hasMessageContaining("ck_recipe_ingredient_quantity");
		assertThatThrownBy(() -> insertIngredient(recipe, food, "100", "0.24"))
				.hasMessageContaining("ck_recipe_ingredient_portions");
		insertIngredient(recipe, food, "5000", "50");
	}

	@Test
	void recipeIngredientsCascadeWithRecipe() {
		UUID coach = insertUser("c1@x.ro", "COACH");
		UUID recipe = insertRecipe(coach, "1", null, "en", "PRIVATE");
		insertIngredient(recipe, anyLibraryFood(), "100", null);
		jdbc.update("DELETE FROM recipe WHERE id = ?", recipe);
		assertThat(jdbc.queryForObject("SELECT count(*) FROM recipe_ingredient WHERE recipe_id = ?", Integer.class,
				recipe)).isZero();
	}

	@Test
	void coachDeletionRemovesRecipesAndFoods() {
		UUID coach = insertUser("c1@x.ro", "COACH");
		UUID own = insertOwnFood(coach);
		UUID library = anyLibraryFood();
		UUID recipe = insertRecipe(coach, "1", null, "en", "PRIVATE");
		insertIngredient(recipe, own, "100", null);
		insertIngredient(recipe, library, "100", null);
		jdbc.update("DELETE FROM app_user WHERE id = ?", coach);
		assertThat(jdbc.queryForObject("SELECT count(*) FROM recipe WHERE id = ?", Integer.class, recipe)).isZero();
		assertThat(jdbc.queryForObject("SELECT count(*) FROM recipe_ingredient WHERE recipe_id = ?", Integer.class,
				recipe)).isZero();
		assertThat(jdbc.queryForObject("SELECT count(*) FROM food WHERE id = ?", Integer.class, own)).isZero();
		assertThat(jdbc.queryForObject("SELECT count(*) FROM food WHERE id = ?", Integer.class, library)).isOne();
	}

	@Test
	void foodInRecipeCannotBeHardDeleted() {
		UUID coach = insertUser("c1@x.ro", "COACH");
		UUID own = insertOwnFood(coach);
		UUID recipe = insertRecipe(coach, "1", null, "en", "PRIVATE");
		insertIngredient(recipe, own, "100", null);
		assertThatThrownBy(() -> jdbc.update("DELETE FROM food WHERE id = ?", own))
				.isInstanceOf(DataIntegrityViolationException.class);
	}

	private UUID insertPlan(UUID coach, String cycle, String status, String endedAt, UUID client, String startDate) {
		return jdbc.queryForObject("""
				INSERT INTO meal_plan (coach_id, name, cycle_days, client_id, start_date, length_days, status, ended_at)
				VALUES (?, 'Plan', ?::int, ?, ?::date, CASE WHEN ?::uuid IS NULL THEN NULL ELSE 7 END, ?, ?::timestamptz)
				RETURNING id
				""", UUID.class, coach, cycle, client, startDate, client, status, endedAt);
	}

	private UUID insertTemplate(UUID coach) {
		return insertPlan(coach, "3", null, null, null, null);
	}

	private UUID insertDay(UUID plan, int index) {
		return jdbc.queryForObject(
				"INSERT INTO meal_plan_day (meal_plan_id, day_index) VALUES (?, ?) RETURNING id", UUID.class, plan,
				index);
	}

	private UUID insertMeal(UUID day) {
		return jdbc.queryForObject(
				"INSERT INTO meal (meal_plan_day_id, meal_type, position) VALUES (?, 'LUNCH', 1) RETURNING id",
				UUID.class, day);
	}

	private UUID insertItem(UUID meal, int position, String kind, UUID food, String quantity, UUID recipe,
			String servings) {
		return jdbc.queryForObject("""
				INSERT INTO meal_item (meal_id, kind, position, food_id, quantity_g, recipe_id, servings,
				                       kcal, protein_g, carbs_g, fat_g, fibre_g)
				VALUES (?, ?, ?, ?, ?::numeric, ?, ?::numeric, 0, 0, 0, 0, 0) RETURNING id
				""", UUID.class, meal, kind, position, food, quantity, recipe, servings);
	}

	private void insertItemIngredient(UUID item, UUID food) {
		jdbc.update("""
				INSERT INTO meal_item_ingredient (meal_item_id, food_id, quantity_g, kcal, protein_g, carbs_g,
				                                  fat_g, fibre_g, position)
				VALUES (?, ?, 50, 0, 0, 0, 0, 0, 1)
				""", item, food);
	}

	private int count(String table) {
		return jdbc.queryForObject("SELECT count(*) FROM " + table, Integer.class);
	}

	@Test
	void mealPlanCopyColumnsAllOrNone() {
		UUID coach = insertUser("c1@x.ro", "COACH");
		UUID client = insertUser("cl@x.ro", "CLIENT");
		assertThatThrownBy(() -> jdbc.update(
				"INSERT INTO meal_plan (coach_id, name, cycle_days, client_id) VALUES (?, 'P', 3, ?)", coach, client))
				.hasMessageContaining("ck_meal_plan_copy");
		insertPlan(coach, "3", "ACTIVE", null, client, "2026-01-01");
	}

	@Test
	void mealPlanRanges() {
		UUID coach = insertUser("c1@x.ro", "COACH");
		assertThatThrownBy(() -> insertPlan(coach, "0", null, null, null, null))
				.hasMessageContaining("ck_meal_plan_cycle");
		assertThatThrownBy(() -> insertPlan(coach, "15", null, null, null, null))
				.hasMessageContaining("ck_meal_plan_cycle");
		UUID client = insertUser("cl@x.ro", "CLIENT");
		assertThatThrownBy(() -> insertPlan(coach, "3", "DRAFT", null, client, "2026-01-01"))
				.hasMessageContaining("ck_meal_plan_status");
		assertThatThrownBy(() -> insertPlan(coach, "3", "ENDED", null, client, "2026-01-01"))
				.hasMessageContaining("ck_meal_plan_ended");
		assertThatThrownBy(() -> insertPlan(coach, "3", null, "2026-01-01T00:00:00Z", null, null))
				.hasMessageContaining("ck_meal_plan_ended");
		insertPlan(coach, "14", "ENDED", "2026-01-01T00:00:00Z", client, "2026-01-01");
	}

	@Test
	void mealPlanDayUniqueButShiftable() {
		UUID coach = insertUser("c1@x.ro", "COACH");
		UUID plan = insertTemplate(coach);
		UUID first = insertDay(plan, 0);
		insertDay(plan, 1);
		insertDay(plan, 2);
		assertThatThrownBy(() -> insertDay(plan, 1)).hasMessageContaining("uq_meal_plan_day");
		jdbc.update("DELETE FROM meal_plan_day WHERE id = ?", first);
		jdbc.update("UPDATE meal_plan_day SET day_index = day_index - 1 WHERE meal_plan_id = ? AND day_index > 0",
				plan);
		assertThat(jdbc.queryForList("SELECT day_index FROM meal_plan_day WHERE meal_plan_id = ? ORDER BY day_index",
				Integer.class, plan)).containsExactly(0, 1);
	}

	@Test
	void mealItemKindShape() {
		UUID coach = insertUser("c1@x.ro", "COACH");
		UUID meal = insertMeal(insertDay(insertTemplate(coach), 0));
		UUID food = anyLibraryFood();
		UUID recipe = insertRecipe(coach, "1", null, "en", "PRIVATE");
		assertThatThrownBy(() -> insertItem(meal, 1, "FOOD", food, null, null, null))
				.hasMessageContaining("ck_meal_item_kind");
		assertThatThrownBy(() -> insertItem(meal, 1, "RECIPE", food, null, recipe, "1"))
				.hasMessageContaining("ck_meal_item_kind");
		assertThatThrownBy(() -> insertItem(meal, 1, "FOOD", food, "100", null, "1"))
				.hasMessageContaining("ck_meal_item_kind");
		insertItem(meal, 1, "FOOD", food, "100", null, null);
		insertItem(meal, 2, "RECIPE", null, null, recipe, "1");
	}

	@Test
	void mealItemRanges() {
		UUID coach = insertUser("c1@x.ro", "COACH");
		UUID meal = insertMeal(insertDay(insertTemplate(coach), 0));
		UUID food = anyLibraryFood();
		UUID recipe = insertRecipe(coach, "1", null, "en", "PRIVATE");
		assertThatThrownBy(() -> insertItem(meal, 1, "RECIPE", null, null, recipe, "0.24"))
				.hasMessageContaining("ck_meal_item_servings");
		assertThatThrownBy(() -> insertItem(meal, 1, "RECIPE", null, null, recipe, "20.01"))
				.hasMessageContaining("ck_meal_item_servings");
		assertThatThrownBy(() -> insertItem(meal, 1, "FOOD", food, "5000.1", null, null))
				.hasMessageContaining("ck_meal_item_quantity");
		insertItem(meal, 1, "FOOD", food, "5000", null, null);
		insertItem(meal, 2, "RECIPE", null, null, recipe, "20");
	}

	@Test
	void mealTreeCascades() {
		UUID coach = insertUser("c1@x.ro", "COACH");
		UUID plan = insertTemplate(coach);
		UUID meal = insertMeal(insertDay(plan, 0));
		UUID recipe = insertRecipe(coach, "1", null, "en", "PRIVATE");
		insertItem(meal, 1, "FOOD", anyLibraryFood(), "100", null, null);
		insertItemIngredient(insertItem(meal, 2, "RECIPE", null, null, recipe, "1"), anyLibraryFood());
		jdbc.update("DELETE FROM meal_plan WHERE id = ?", plan);
		assertThat(count("meal_plan_day") + count("meal") + count("meal_item") + count("meal_item_ingredient"))
				.isZero();
	}

	@Test
	void coachDeletionRemovesMealPlans() {
		UUID coach = insertUser("c1@x.ro", "COACH");
		UUID own = insertOwnFood(coach);
		UUID library = anyLibraryFood();
		UUID recipe = insertRecipe(coach, "1", null, "en", "PRIVATE");
		insertIngredient(recipe, own, "100", null);
		UUID meal = insertMeal(insertDay(insertTemplate(coach), 0));
		insertItem(meal, 1, "FOOD", own, "100", null, null);
		insertItem(meal, 2, "FOOD", library, "100", null, null);
		insertItemIngredient(insertItem(meal, 3, "RECIPE", null, null, recipe, "1"), own);
		jdbc.update("DELETE FROM app_user WHERE id = ?", coach);
		assertThat(count("meal_plan") + count("meal_plan_day") + count("meal") + count("meal_item")
				+ count("meal_item_ingredient") + count("recipe") + count("recipe_ingredient")).isZero();
		assertThat(jdbc.queryForObject("SELECT count(*) FROM food WHERE id = ?", Integer.class, own)).isZero();
		assertThat(jdbc.queryForObject("SELECT count(*) FROM food WHERE id = ?", Integer.class, library)).isOne();
	}


	private void insertTarget(UUID client, String validFrom, String validTo, String origin) {
		jdbc.update("""
				INSERT INTO nutrition_target (client_id, valid_from, valid_to, kcal, protein_g, carbs_g, fat_g, origin)
				VALUES (?, ?::date, ?::date, 2000, 140, 220, 60, ?)
				""", client, validFrom, validTo, origin);
	}

	@Test
	void oneCurrentNutritionTargetPerClient() {
		UUID client = insertUser("cl@x.ro", "CLIENT");
		insertTarget(client, "2026-11-01", null, "CALCULATED");
		assertThatThrownBy(() -> insertTarget(client, "2026-11-10", null, "CALCULATED"))
				.isInstanceOf(DataIntegrityViolationException.class).hasMessageContaining("ux_nutrition_target_current");
	}

	@Test
	void nutritionTargetRangeMustNotEndBeforeItStarts() {
		UUID client = insertUser("cl@x.ro", "CLIENT");
		assertThatThrownBy(() -> insertTarget(client, "2026-11-10", "2026-11-09", "CALCULATED"))
				.hasMessageContaining("ck_nutrition_target_range");
		insertTarget(client, "2026-11-10", "2026-11-10", "CALCULATED");
	}

	@Test
	void nutritionTargetOriginIsChecked() {
		UUID client = insertUser("cl@x.ro", "CLIENT");
		assertThatThrownBy(() -> insertTarget(client, "2026-11-10", null, "GUESSED"))
				.hasMessageContaining("ck_nutrition_target_origin");
	}

	@Test
	void nutritionTargetOnePerStartDay() {
		UUID client = insertUser("cl@x.ro", "CLIENT");
		insertTarget(client, "2026-11-10", "2026-11-10", "CALCULATED");
		assertThatThrownBy(() -> insertTarget(client, "2026-11-10", null, "MANUAL_OVERRIDE"))
				.hasMessageContaining("uq_nutrition_target_day");
	}

	@Test
	void nutritionTargetAndCalculationCascadeWithClient() {
		UUID client = insertUser("cl@x.ro", "CLIENT");
		insertTarget(client, "2026-11-10", null, "CALCULATED");
		jdbc.update("""
				INSERT INTO calculation (nutrition_target_id, formula, inputs, bmr, tdee, goal_adjustment_kcal,
				    macro_split, calculated_at)
				SELECT id, 'MIFFLIN_ST_JEOR', '{}'::jsonb, 1780.0, 2759.0, -552, '{}'::jsonb, now()
				FROM nutrition_target
				""");
		assertThat(jdbc.queryForObject("SELECT count(*) FROM calculation", Integer.class)).isEqualTo(1);

		jdbc.update("DELETE FROM app_user WHERE id = ?", client);

		assertThat(jdbc.queryForObject("SELECT count(*) FROM nutrition_target", Integer.class)).isZero();
		assertThat(jdbc.queryForObject("SELECT count(*) FROM calculation", Integer.class)).isZero();
	}

	private UUID insertDiary(UUID client, String date) {
		UUID id = UUID.randomUUID();
		jdbc.update("INSERT INTO food_diary (id, client_id, date) VALUES (?, ?, ?::date)", id, client, date);
		return id;
	}

	private void insertEntry(UUID diary, String mealType, String kind, String quantityG, String portions,
			String servings, String kcal) {
		jdbc.update("""
				INSERT INTO food_diary_entry (diary_id, meal_type, position, kind, name, quantity_g, portion_count,
				    servings, kcal, protein_g, carbs_g, fat_g, fibre_g, logged_at)
				VALUES (?, ?, 0, ?, 'Item', ?::numeric, ?::numeric, ?::numeric, ?::numeric, 1, 1, 1, 1, now())
				""", diary, mealType, kind, quantityG, portions, servings, kcal);
	}

	private UUID diaryFor(String email) {
		return insertDiary(insertUser(email, "CLIENT"), "2026-11-10");
	}

	@Test
	void diaryUniquePerClientAndDate() {
		UUID client = insertUser("cl@x.ro", "CLIENT");
		insertDiary(client, "2026-11-10");
		insertDiary(client, "2026-11-11");
		assertThatThrownBy(() -> insertDiary(client, "2026-11-10")).hasMessageContaining("uq_food_diary_day");
	}

	@Test
	void diaryEntryFoodNeedsQuantity() {
		UUID diary = diaryFor("cl@x.ro");
		insertEntry(diary, "LUNCH", "FOOD", "100", null, null, "50");
		assertThatThrownBy(() -> insertEntry(diary, "LUNCH", "FOOD", null, null, null, "50"))
				.hasMessageContaining("ck_diary_entry_shape");
		assertThatThrownBy(() -> insertEntry(diary, "LUNCH", "FOOD", "100", null, "1", "50"))
				.hasMessageContaining("ck_diary_entry_shape");
	}

	@Test
	void diaryEntryRecipeNeedsServingsOnly() {
		UUID diary = diaryFor("cl@x.ro");
		insertEntry(diary, "LUNCH", "RECIPE", null, null, "1.5", "50");
		assertThatThrownBy(() -> insertEntry(diary, "LUNCH", "RECIPE", null, null, null, "50"))
				.hasMessageContaining("ck_diary_entry_shape");
		assertThatThrownBy(() -> insertEntry(diary, "LUNCH", "RECIPE", "100", null, "1", "50"))
				.hasMessageContaining("ck_diary_entry_shape");
		assertThatThrownBy(() -> insertEntry(diary, "LUNCH", "RECIPE", null, "1", "1", "50"))
				.hasMessageContaining("ck_diary_entry_shape");
	}

	@Test
	void diaryEntryRangesChecked() {
		UUID diary = diaryFor("cl@x.ro");
		insertEntry(diary, "LUNCH", "FOOD", "1", "0.25", null, "0");
		insertEntry(diary, "LUNCH", "FOOD", "5000", "50", null, "0");
		insertEntry(diary, "LUNCH", "RECIPE", null, null, "20", "0");
		assertThatThrownBy(() -> insertEntry(diary, "LUNCH", "FOOD", "0", null, null, "1"))
				.hasMessageContaining("ck_diary_entry_quantity");
		assertThatThrownBy(() -> insertEntry(diary, "LUNCH", "FOOD", "5000.1", null, null, "1"))
				.hasMessageContaining("ck_diary_entry_quantity");
		assertThatThrownBy(() -> insertEntry(diary, "LUNCH", "FOOD", "100", "0.24", null, "1"))
				.hasMessageContaining("ck_diary_entry_portions");
		assertThatThrownBy(() -> insertEntry(diary, "LUNCH", "RECIPE", null, null, "20.01", "1"))
				.hasMessageContaining("ck_diary_entry_servings");
		assertThatThrownBy(() -> insertEntry(diary, "LUNCH", "FOOD", "100", null, null, "-1"))
				.hasMessageContaining("ck_diary_entry_nutrients");
	}

	@Test
	void diaryEntryMealTypeAndKindChecked() {
		UUID diary = diaryFor("cl@x.ro");
		assertThatThrownBy(() -> insertEntry(diary, "BRUNCH", "FOOD", "100", null, null, "1"))
				.hasMessageContaining("ck_diary_entry_meal_type");
		assertThatThrownBy(() -> insertEntry(diary, "LUNCH", "DRINK", "100", null, null, "1"))
				.hasMessageContaining("ck_diary_entry_kind");
	}

	@Test
	void deletingFoodNullsDiaryLink() {
		UUID client = insertUser("cl@x.ro", "CLIENT");
		UUID diary = insertDiary(client, "2026-11-10");
		UUID food = UUID.randomUUID();
		jdbc.update("""
				INSERT INTO food (id, name, kcal_100g, protein_100g, carbs_100g, fat_100g, source)
				VALUES (?, 'Oats', 380, 13, 60, 7, 'SYSTEM')""", food);
		insertEntry(diary, "LUNCH", "FOOD", "100", null, null, "380");
		jdbc.update("UPDATE food_diary_entry SET food_id = ?", food);

		jdbc.update("DELETE FROM food WHERE id = ?", food);

		assertThat(jdbc.queryForObject("SELECT count(*) FROM food_diary_entry", Integer.class)).isEqualTo(1);
		assertThat(jdbc.queryForObject("SELECT food_id FROM food_diary_entry", UUID.class)).isNull();
		assertThat(jdbc.queryForObject("SELECT name FROM food_diary_entry", String.class)).isEqualTo("Item");
	}

	@Test
	void deletingClientDeletesDiary() {
		UUID client = insertUser("cl@x.ro", "CLIENT");
		insertEntry(insertDiary(client, "2026-11-10"), "LUNCH", "FOOD", "100", null, null, "1");

		jdbc.update("DELETE FROM app_user WHERE id = ?", client);

		assertThat(jdbc.queryForObject("SELECT count(*) FROM food_diary", Integer.class)).isZero();
		assertThat(jdbc.queryForObject("SELECT count(*) FROM food_diary_entry", Integer.class)).isZero();
	}

}
