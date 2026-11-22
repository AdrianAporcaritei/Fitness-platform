package com.anafitlab.backend.nutrition;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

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
import com.anafitlab.backend.client.entity.CoachClient;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.client.repository.CoachClientRepository;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.MutableClock;
import com.anafitlab.backend.support.TestFixtures;
import com.anafitlab.backend.support.TestSupportConfig;

class NutritionTargetsTest extends IntegrationTestBase {

	@Autowired
	MockMvc mockMvc;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	CoachClientRepository links;

	@Autowired
	MutableClock testClock;

	@Autowired
	JdbcTemplate jdbc;

	private AppUser coach;
	private AppUser client;

	@BeforeEach
	void setUp() {
		testClock.set(Instant.parse("2026-11-22T10:00:00Z"));
		coach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "c@x.test");
		client = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
	}

	private void profile(AppUser who, String birth, String sex, String heightCm, String activity, String formula) {
		jdbc.update("""
				INSERT INTO client_profile (user_id, birth_date, sex, height_cm, activity_level, bmr_formula)
				VALUES (?, ?::date, ?, ?::numeric, ?, ?)
				""", who.getId(), birth, sex, heightCm, activity, formula);
	}

	/** The male subject: 30 years old on 2026-11-22, 180 cm. */
	private void maleProfile(String formula) {
		profile(client, "1996-06-01", "MALE", "180", "MODERATE", formula);
	}

	private void measurement(AppUser who, String date, String weight, String bodyFat) {
		jdbc.update("""
				INSERT INTO progress_measurement (client_id, measured_on, weight_kg, body_fat_pct, recorded_by)
				VALUES (?, ?::date, ?::numeric, ?::numeric, ?)
				""", who.getId(), date, weight, bodyFat, who.getId());
	}

	private void goal(AppUser who, String type, String status, String createdAt) {
		jdbc.update("""
				INSERT INTO goal (client_id, type, status, created_at, closed_at)
				VALUES (?, ?, ?, ?::timestamptz, CASE WHEN ? = 'ACTIVE' THEN NULL ELSE ?::timestamptz END)
				""", who.getId(), type, status, createdAt, status, createdAt);
	}

	private ResultActions preview(AppUser actor, UUID clientId, String body) throws Exception {
		return mockMvc.perform(post("/api/v1/clients/{id}/nutrition-targets/preview", clientId)
			.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor))
			.contentType(MediaType.APPLICATION_JSON)
			.content(body));
	}

	private void expectField(ResultActions result, String field, String code) throws Exception {
		result.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("VALIDATION_FAILED"))
			.andExpect(jsonPath("$.errors[0].field").value(field))
			.andExpect(jsonPath("$.errors[0].code").value(code));
	}

	private void changeStatus(CoachClient link, RelationshipStatus status) {
		link.setStatus(status);
		if (status == RelationshipStatus.ENDED) {
			link.setEndedAt(TestSupportConfig.START);
		}
		links.save(link);
	}

	@Test
	void previewReturnsInputsAndSavesNothing() throws Exception {
		maleProfile("MIFFLIN_ST_JEOR");
		measurement(client, "2026-11-20", "80", null);
		goal(client, "WEIGHT_LOSS", "ACTIVE", "2026-11-01T00:00:00Z");

		preview(coach, client.getId(), "{}").andExpect(status().isOk())
			.andExpect(jsonPath("$.formula").value("MIFFLIN_ST_JEOR"))
			.andExpect(jsonPath("$.inputs.adjustmentPct").value(-20))
			.andExpect(jsonPath("$.inputs.weightKg").value(80))
			.andExpect(jsonPath("$.inputs.weightMeasuredOn").value("2026-11-20"))
			.andExpect(jsonPath("$.inputs.heightCm").value(180))
			.andExpect(jsonPath("$.inputs.ageYears").value(30))
			.andExpect(jsonPath("$.inputs.sex").value("MALE"))
			.andExpect(jsonPath("$.inputs.activityLevel").value("MODERATE"))
			.andExpect(jsonPath("$.inputs.proteinGPerKg").value(1.8))
			.andExpect(jsonPath("$.inputs.fatGPerKg").value(0.8))
			.andExpect(jsonPath("$.inputs.bodyFatPct").value(nullValue()))
			.andExpect(jsonPath("$.inputs.bodyFatMeasuredOn").value(nullValue()))
			.andExpect(jsonPath("$.bmr").value(1780.0))
			.andExpect(jsonPath("$.kcal").value(2207))
			.andExpect(jsonPath("$.carbsG").value(264));

		assertThat(jdbc.queryForObject("SELECT count(*) FROM nutrition_target", Integer.class)).isZero();
		assertThat(jdbc.queryForObject("SELECT count(*) FROM calculation", Integer.class)).isZero();
	}

	@Test
	void previewUsesExplicitParameters() throws Exception {
		maleProfile("MIFFLIN_ST_JEOR");
		measurement(client, "2026-11-20", "80", null);
		goal(client, "WEIGHT_LOSS", "ACTIVE", "2026-11-01T00:00:00Z");

		preview(coach, client.getId(), "{\"adjustmentPct\":0,\"proteinGPerKg\":2.0,\"fatGPerKg\":1.0}")
			.andExpect(status().isOk())
			.andExpect(jsonPath("$.inputs.adjustmentPct").value(0))
			.andExpect(jsonPath("$.inputs.proteinGPerKg").value(2.0))
			.andExpect(jsonPath("$.inputs.fatGPerKg").value(1.0))
			.andExpect(jsonPath("$.adjustmentKcal").value(0))
			.andExpect(jsonPath("$.proteinG").value(160))
			.andExpect(jsonPath("$.fatG").value(80));
	}

	@Test
	void defaultsWithoutGoalOrWithClosedGoal() throws Exception {
		maleProfile("MIFFLIN_ST_JEOR");
		measurement(client, "2026-11-20", "80", null);

		preview(coach, client.getId(), "{}").andExpect(status().isOk())
			.andExpect(jsonPath("$.inputs.adjustmentPct").value(0));

		goal(client, "WEIGHT_LOSS", "ACHIEVED", "2026-10-01T00:00:00Z");
		goal(client, "MUSCLE_GAIN", "ACTIVE", "2026-11-01T00:00:00Z");

		preview(coach, client.getId(), "{}").andExpect(status().isOk())
			.andExpect(jsonPath("$.inputs.adjustmentPct").value(10));
	}

	@Test
	void weightAndBodyFatPickedIndependently() throws Exception {
		maleProfile("KATCH_MCARDLE");
		measurement(client, "2026-11-20", "82", null);
		measurement(client, "2026-11-18", "81", "22");
		measurement(client, "2026-11-23", "90", "30");

		preview(coach, client.getId(), "{}").andExpect(status().isOk())
			.andExpect(jsonPath("$.inputs.weightKg").value(82))
			.andExpect(jsonPath("$.inputs.weightMeasuredOn").value("2026-11-20"))
			.andExpect(jsonPath("$.inputs.bodyFatPct").value(22.0))
			.andExpect(jsonPath("$.inputs.bodyFatMeasuredOn").value("2026-11-18"));
	}

	@Test
	void missingDataIn409Order() throws Exception {
		preview(coach, client.getId(), "{}").andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("PROFILE_REQUIRED"));

		maleProfile("CUNNINGHAM");
		preview(coach, client.getId(), "{}").andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("WEIGHT_REQUIRED"));

		measurement(client, "2026-11-20", "80", null);
		preview(coach, client.getId(), "{}").andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("BODY_FAT_REQUIRED"));

		jdbc.update("UPDATE client_profile SET bmr_formula = 'MIFFLIN_ST_JEOR' WHERE user_id = ?", client.getId());
		preview(coach, client.getId(), "{}").andExpect(status().isOk());
	}

	@Test
	void parameterRanges() throws Exception {
		maleProfile("MIFFLIN_ST_JEOR");
		measurement(client, "2026-11-20", "80", null);

		expectField(preview(coach, client.getId(), "{\"adjustmentPct\":41}"), "adjustmentPct", "OUT_OF_RANGE");
		expectField(preview(coach, client.getId(), "{\"proteinGPerKg\":0.4}"), "proteinGPerKg", "OUT_OF_RANGE");
		expectField(preview(coach, client.getId(), "{\"fatGPerKg\":2.1}"), "fatGPerKg", "OUT_OF_RANGE");
		expectField(preview(coach, client.getId(), "{\"proteinGPerKg\":1.85}"), "proteinGPerKg", "OUT_OF_RANGE");
	}

	@Test
	void macrosExceedKcal() throws Exception {
		maleProfile("MIFFLIN_ST_JEOR");
		measurement(client, "2026-11-20", "80", null);

		expectField(preview(coach, client.getId(),
				"{\"adjustmentPct\":-40,\"proteinGPerKg\":4.0,\"fatGPerKg\":2.0}"), "kcal", "MACROS_EXCEED_KCAL");
	}

	@Test
	void previewAccess() throws Exception {
		maleProfile("MIFFLIN_ST_JEOR");
		measurement(client, "2026-11-20", "80", null);
		AppUser admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "a@x.test");
		AppUser other = fixtures.user(Role.COACH, UserStatus.ACTIVE, "o@x.test");

		preview(client, client.getId(), "{}").andExpect(status().isForbidden());
		preview(admin, client.getId(), "{}").andExpect(status().isForbidden());
		preview(other, client.getId(), "{}").andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("CLIENT_NOT_FOUND"));

		CoachClient link = links.findCurrentByCoachIdAndClientId(coach.getId(), client.getId()).orElseThrow();
		changeStatus(link, RelationshipStatus.PAUSED);
		preview(coach, client.getId(), "{}").andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("CLIENT_NOT_FOUND"));
		changeStatus(link, RelationshipStatus.ENDED);
		preview(coach, client.getId(), "{}").andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("CLIENT_NOT_FOUND"));
	}

}
