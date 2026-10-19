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

}
