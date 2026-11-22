package com.anafitlab.backend.nutrition;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Instant;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.atomic.AtomicInteger;

import javax.sql.DataSource;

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
import com.anafitlab.backend.support.RowLockRace;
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

	@Autowired
	DataSource dataSource;

	/** The preview's numbers for {@link #ready()}, sent with the default calculation parameters. */
	private static final String CALCULATED = "{\"kcal\":2207,\"proteinG\":144,\"carbsG\":264,\"fatG\":64,\"calculation\":{}}";

	private static final String HAND_TYPED = "{\"kcal\":2000,\"proteinG\":150,\"carbsG\":200,\"fatG\":70}";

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

	/** Male, Mifflin-St Jeor, 80 kg on 2026-11-20, losing weight: the preview gives 2207 kcal, 144/264/64 g. */
	private void ready() {
		maleProfile("MIFFLIN_ST_JEOR");
		measurement(client, "2026-11-20", "80", null);
		goal(client, "WEIGHT_LOSS", "ACTIVE", "2026-11-01T00:00:00Z");
	}

	private ResultActions save(AppUser actor, UUID clientId, String body) throws Exception {
		return mockMvc.perform(post("/api/v1/clients/{id}/nutrition-targets", clientId)
			.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor))
			.contentType(MediaType.APPLICATION_JSON)
			.content(body));
	}

	private ResultActions list(AppUser actor, UUID clientId) throws Exception {
		return mockMvc.perform(get("/api/v1/clients/{id}/nutrition-targets", clientId)
			.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor)));
	}

	private int count(String table) {
		return jdbc.queryForObject("SELECT count(*) FROM " + table, Integer.class);
	}

	@Test
	void saveCalculatedTarget() throws Exception {
		ready();

		save(coach, client.getId(), CALCULATED).andExpect(status().isCreated())
			.andExpect(jsonPath("$.id").exists())
			.andExpect(jsonPath("$.origin").value("CALCULATED"))
			.andExpect(jsonPath("$.validFrom").value("2026-11-22"))
			.andExpect(jsonPath("$.validTo").value(nullValue()))
			.andExpect(jsonPath("$.kcal").value(2207))
			.andExpect(jsonPath("$.proteinG").value(144))
			.andExpect(jsonPath("$.setBy.id").value(coach.getId().toString()))
			.andExpect(jsonPath("$.setBy.firstName").value(coach.getFirstName()))
			.andExpect(jsonPath("$.calculation.formula").value("MIFFLIN_ST_JEOR"))
			.andExpect(jsonPath("$.calculation.bmr").value(1780.0))
			.andExpect(jsonPath("$.calculation.kcal").value(2207))
			.andExpect(jsonPath("$.calculation.inputs.weightMeasuredOn").value("2026-11-20"))
			.andExpect(jsonPath("$.calculation.inputs.adjustmentPct").value(-20));

		list(coach, client.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$.length()").value(1))
			.andExpect(jsonPath("$[0].origin").value("CALCULATED"))
			.andExpect(jsonPath("$[0].proteinG").value(144.0))
			.andExpect(jsonPath("$[0].calculation.bmr").value(1780.0))
			.andExpect(jsonPath("$[0].calculation.tdee").exists())
			.andExpect(jsonPath("$[0].calculation.carbsG").value(264))
			.andExpect(jsonPath("$[0].calculation.inputs.weightMeasuredOn").value("2026-11-20"))
			.andExpect(jsonPath("$[0].calculation.inputs.sex").value("MALE"));
		assertThat(count("calculation")).isEqualTo(1);
	}

	@Test
	void editedNumbersAreManualOverride() throws Exception {
		ready();

		save(coach, client.getId(), CALCULATED.replace("2207", "2100")).andExpect(status().isCreated())
			.andExpect(jsonPath("$.origin").value("MANUAL_OVERRIDE"))
			.andExpect(jsonPath("$.kcal").value(2100))
			.andExpect(jsonPath("$.calculation.kcal").value(2207));
	}

	@Test
	void decimalEqualIsStillCalculated() throws Exception {
		ready();

		save(coach, client.getId(), CALCULATED.replace("\"proteinG\":144", "\"proteinG\":144.0"))
			.andExpect(status().isCreated())
			.andExpect(jsonPath("$.origin").value("CALCULATED"));
	}

	@Test
	void handTypedTarget() throws Exception {
		save(coach, client.getId(), HAND_TYPED).andExpect(status().isCreated())
			.andExpect(jsonPath("$.origin").value("MANUAL_OVERRIDE"))
			.andExpect(jsonPath("$.calculation").value(nullValue()));

		assertThat(count("nutrition_target")).isEqualTo(1);
		assertThat(count("calculation")).isZero();
	}

	@Test
	void newTargetClosesPrevious() throws Exception {
		save(coach, client.getId(), HAND_TYPED).andExpect(status().isCreated());
		testClock.set(Instant.parse("2026-11-25T10:00:00Z"));
		save(coach, client.getId(), HAND_TYPED.replace("2000", "1900")).andExpect(status().isCreated());

		list(client, client.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$.length()").value(2))
			.andExpect(jsonPath("$[0].validFrom").value("2026-11-25"))
			.andExpect(jsonPath("$[0].validTo").value(nullValue()))
			.andExpect(jsonPath("$[0].kcal").value(1900))
			.andExpect(jsonPath("$[1].validFrom").value("2026-11-22"))
			.andExpect(jsonPath("$[1].validTo").value("2026-11-24"))
			.andExpect(jsonPath("$[1].kcal").value(2000));
	}

	@Test
	void sameDaySaveReplaces() throws Exception {
		ready();
		save(coach, client.getId(), CALCULATED).andExpect(status().isCreated());
		save(coach, client.getId(), CALCULATED.replace("2207", "2100")).andExpect(status().isCreated());

		list(coach, client.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$.length()").value(1))
			.andExpect(jsonPath("$[0].kcal").value(2100))
			.andExpect(jsonPath("$[0].validTo").value(nullValue()));
		assertThat(count("calculation")).isEqualTo(1);
	}

	@Test
	void todayMovedBackReplaces() throws Exception {
		testClock.set(Instant.parse("2026-11-22T11:30:00Z"));
		jdbc.update("UPDATE app_user SET timezone = 'Pacific/Auckland' WHERE id = ?", client.getId());
		save(coach, client.getId(), HAND_TYPED).andExpect(status().isCreated())
			.andExpect(jsonPath("$.validFrom").value("2026-11-23"));

		jdbc.update("UPDATE app_user SET timezone = 'UTC' WHERE id = ?", client.getId());
		save(coach, client.getId(), HAND_TYPED.replace("2000", "1900")).andExpect(status().isCreated())
			.andExpect(jsonPath("$.validFrom").value("2026-11-22"));

		list(coach, client.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$.length()").value(1))
			.andExpect(jsonPath("$[0].validFrom").value("2026-11-22"))
			.andExpect(jsonPath("$[0].kcal").value(1900));
	}

	private void timezone(String zone) {
		jdbc.update("UPDATE app_user SET timezone = ? WHERE id = ?", zone, client.getId());
	}

	private List<String> ranges() {
		return jdbc.queryForList("""
				SELECT valid_from || '..' || coalesce(valid_to::text, 'null') || ' ' || kcal
				FROM nutrition_target WHERE client_id = ? ORDER BY valid_from
				""", String.class, client.getId());
	}

	@Test
	void timezoneRoundTripReplacesEverythingFromToday() throws Exception {
		testClock.set(Instant.parse("2026-11-22T11:30:00Z"));
		timezone("UTC");
		save(coach, client.getId(), HAND_TYPED).andExpect(status().isCreated());
		timezone("Pacific/Auckland");
		save(coach, client.getId(), HAND_TYPED.replace("2000", "1900")).andExpect(status().isCreated())
			.andExpect(jsonPath("$.validFrom").value("2026-11-23"));
		assertThat(ranges()).containsExactly("2026-11-22..2026-11-22 2000", "2026-11-23..null 1900");

		timezone("UTC");
		save(coach, client.getId(), HAND_TYPED.replace("2000", "1800")).andExpect(status().isCreated())
			.andExpect(jsonPath("$.validFrom").value("2026-11-22"));
		assertThat(ranges()).containsExactly("2026-11-22..null 1800");
	}

	@Test
	void timezoneRoundTripTrimsEarlierTarget() throws Exception {
		testClock.set(Instant.parse("2026-11-20T11:30:00Z"));
		timezone("UTC");
		save(coach, client.getId(), HAND_TYPED).andExpect(status().isCreated());
		testClock.set(Instant.parse("2026-11-22T11:30:00Z"));
		timezone("Pacific/Auckland");
		save(coach, client.getId(), HAND_TYPED.replace("2000", "1900")).andExpect(status().isCreated());
		assertThat(ranges()).containsExactly("2026-11-20..2026-11-22 2000", "2026-11-23..null 1900");

		timezone("UTC");
		save(coach, client.getId(), HAND_TYPED.replace("2000", "1800")).andExpect(status().isCreated());
		assertThat(ranges()).containsExactly("2026-11-20..2026-11-21 2000", "2026-11-22..null 1800");
	}

	@Test
	void onlyFatDiffersIsManualOverride() throws Exception {
		ready();

		save(coach, client.getId(), CALCULATED.replace("\"fatG\":64", "\"fatG\":65"))
			.andExpect(status().isCreated())
			.andExpect(jsonPath("$.origin").value("MANUAL_OVERRIDE"))
			.andExpect(jsonPath("$.calculation.fatG").value(64));
	}

	@Test
	void savedNumbersHaveOneDecimal() throws Exception {
		String created = save(coach, client.getId(), HAND_TYPED).andExpect(status().isCreated())
			.andReturn()
			.getResponse()
			.getContentAsString();
		String listed = list(coach, client.getId()).andReturn().getResponse().getContentAsString();

		assertThat(created).contains("\"proteinG\":150.0", "\"carbsG\":200.0", "\"fatG\":70.0");
		assertThat(listed).contains("\"proteinG\":150.0", "\"carbsG\":200.0", "\"fatG\":70.0");
	}

	@Test
	void concurrentSavesLeaveOneCurrent() throws Exception {
		ready();
		List<AtomicInteger> statuses = List.of(new AtomicInteger(), new AtomicInteger());
		Runnable[] saves = new Runnable[2];
		for (int i = 0; i < 2; i++) {
			int n = i;
			saves[i] = () -> {
				try {
					statuses.get(n).set(save(coach, client.getId(), CALCULATED).andReturn().getResponse().getStatus());
				}
				catch (Exception e) {
					throw new IllegalStateException(e);
				}
			};
		}

		List<Throwable> outcomes = RowLockRace.runAll(dataSource,
				"SELECT 1 FROM coach_client WHERE client_id = ? FOR UPDATE", client.getId(), saves);

		assertThat(outcomes).containsOnlyNulls();
		assertThat(List.of(statuses.get(0).get(), statuses.get(1).get())).containsExactly(201, 201);
		assertThat(count("nutrition_target")).isEqualTo(1);
		assertThat(jdbc.queryForObject("SELECT count(*) FROM nutrition_target WHERE valid_to IS NULL", Integer.class))
			.isEqualTo(1);
		assertThat(count("calculation")).isEqualTo(1);
	}

	@Test
	void savedTargetIgnoresLaterMeasurements() throws Exception {
		ready();
		save(coach, client.getId(), CALCULATED).andExpect(status().isCreated());
		measurement(client, "2026-11-22", "70", null);

		list(client, client.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$[0].kcal").value(2207))
			.andExpect(jsonPath("$[0].calculation.kcal").value(2207))
			.andExpect(jsonPath("$[0].calculation.inputs.weightKg").value(80));
	}

	@Test
	void saveValidation() throws Exception {
		ready();

		expectField(save(coach, client.getId(), HAND_TYPED.replace("2000", "799")), "kcal", "OUT_OF_RANGE");
		expectField(save(coach, client.getId(), HAND_TYPED.replace("2000", "6001")), "kcal", "OUT_OF_RANGE");
		expectField(save(coach, client.getId(), HAND_TYPED.replace("150", "-1")), "proteinG", "OUT_OF_RANGE");
		expectField(save(coach, client.getId(), HAND_TYPED.replace("150", "1000.1")), "proteinG", "OUT_OF_RANGE");
		expectField(save(coach, client.getId(), HAND_TYPED.replace("150", "12.34")), "proteinG", "OUT_OF_RANGE");
		expectField(save(coach, client.getId(), HAND_TYPED.replace(",\"fatG\":70", "")), "fatG", "REQUIRED");
		expectField(save(coach, client.getId(), HAND_TYPED.replace("}",
				",\"calculation\":{\"adjustmentPct\":-40,\"proteinGPerKg\":4.0,\"fatGPerKg\":2.0}}")), "kcal",
				"MACROS_EXCEED_KCAL");
		assertThat(count("nutrition_target")).isZero();

		// Hand-typed numbers need not add up: 4*10 + 4*10 + 9*10 is far from 3000.
		save(coach, client.getId(), "{\"kcal\":3000,\"proteinG\":10,\"carbsG\":10,\"fatG\":10}")
			.andExpect(status().isCreated());
	}

	@Test
	void listAccess() throws Exception {
		AppUser admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "a@x.test");
		save(coach, client.getId(), HAND_TYPED).andExpect(status().isCreated());

		list(client, client.getId()).andExpect(status().isOk()).andExpect(jsonPath("$.length()").value(1));
		save(client, client.getId(), HAND_TYPED).andExpect(status().isForbidden());
		list(admin, client.getId()).andExpect(status().isForbidden());
		save(admin, client.getId(), HAND_TYPED).andExpect(status().isForbidden());

		CoachClient link = links.findCurrentByCoachIdAndClientId(coach.getId(), client.getId()).orElseThrow();
		changeStatus(link, RelationshipStatus.PAUSED);
		list(coach, client.getId()).andExpect(status().isOk()).andExpect(jsonPath("$.length()").value(1));
		save(coach, client.getId(), HAND_TYPED).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("CLIENT_NOT_FOUND"));

		changeStatus(link, RelationshipStatus.ENDED);
		list(coach, client.getId()).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("CLIENT_NOT_FOUND"));

		AppUser newCoach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "n@x.test");
		fixtures.link(newCoach, client, RelationshipStatus.ACTIVE);
		list(newCoach, client.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$[0].setBy.id").value(coach.getId().toString()))
			.andExpect(jsonPath("$[0].setBy.role").value("COACH"));

		fixtures.delete(coach);
		list(newCoach, client.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$.length()").value(1))
			.andExpect(jsonPath("$[0].setBy").value(nullValue()));
	}

}
