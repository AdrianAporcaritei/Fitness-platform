package com.anafitlab.backend.profile;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasItem;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.support.AuditRows;
import com.anafitlab.backend.support.AuditRows.AuditRow;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.MutableClock;
import com.anafitlab.backend.support.TestFixtures;
import com.anafitlab.backend.support.TestSupportConfig;

class ClientProfileTest extends IntegrationTestBase {

	private static final LocalDate TODAY = TestSupportConfig.START.atZone(ZoneOffset.UTC).toLocalDate();

	@Autowired
	MockMvc mockMvc;

	@Autowired
	AuditRows auditRows;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	MutableClock clock;

	private AppUser coach(String email) {
		return fixtures.user(Role.COACH, UserStatus.ACTIVE, email);
	}

	private AppUser client(String email) {
		return fixtures.user(Role.CLIENT, UserStatus.ACTIVE, email);
	}

	private static String body(String birthDate, String height, String extra) {
		return "{\"birthDate\":\"" + birthDate + "\",\"sex\":\"FEMALE\",\"heightCm\":" + height
				+ ",\"activityLevel\":\"MODERATE\"" + extra + "}";
	}

	private static String valid(String extra) {
		return body("1990-05-20", "170.5", extra);
	}

	private ResultActions save(AppUser actor, UUID clientId, String json) throws Exception {
		return mockMvc.perform(put("/api/v1/clients/{id}/profile", clientId)
				.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor)).contentType(MediaType.APPLICATION_JSON)
				.content(json));
	}

	private ResultActions read(AppUser actor, UUID clientId) throws Exception {
		return mockMvc.perform(get("/api/v1/clients/{id}/profile", clientId).header(HttpHeaders.AUTHORIZATION,
				fixtures.bearer(actor)));
	}

	@Test
	void missingProfileIs404() throws Exception {
		AppUser client = client("cl@x.test");
		read(client, client.getId()).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("CLIENT_PROFILE_NOT_FOUND"));
	}

	@Test
	void clientFirstSaveCreates201WithDefaultFormula() throws Exception {
		AppUser client = client("cl@x.test");
		save(client, client.getId(), valid(",\"dietaryPreference\":\"VEGAN\"")).andExpect(status().isCreated())
			.andExpect(jsonPath("$.bmrFormula").value("MIFFLIN_ST_JEOR"))
			.andExpect(jsonPath("$.birthDate").value("1990-05-20"))
			.andExpect(jsonPath("$.sex").value("FEMALE"))
			.andExpect(jsonPath("$.heightCm").value(170.5))
			.andExpect(jsonPath("$.activityLevel").value("MODERATE"))
			.andExpect(jsonPath("$.dietaryPreference").value("VEGAN"))
			.andExpect(jsonPath("$.updatedAt").exists());
		save(client, client.getId(), valid("")).andExpect(status().isOk())
			.andExpect(jsonPath("$.dietaryPreference").value(org.hamcrest.Matchers.nullValue()));
		read(client, client.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$.bmrFormula").value("MIFFLIN_ST_JEOR"));
	}

	@Test
	void clientCannotChangeFormula() throws Exception {
		AppUser client = client("cl@x.test");
		save(client, client.getId(), valid("")).andExpect(status().isCreated());
		save(client, client.getId(), valid(",\"bmrFormula\":\"KATCH_MCARDLE\"")).andExpect(status().isForbidden())
			.andExpect(jsonPath("$.code").value("BMR_FORMULA_COACH_ONLY"));
		save(client, client.getId(), valid(",\"bmrFormula\":\"MIFFLIN_ST_JEOR\"")).andExpect(status().isOk());
	}

	@Test
	void clientCannotSetNonDefaultFormulaOnFirstSave() throws Exception {
		AppUser client = client("cl@x.test");
		save(client, client.getId(), valid(",\"bmrFormula\":\"OXFORD\"")).andExpect(status().isForbidden())
			.andExpect(jsonPath("$.code").value("BMR_FORMULA_COACH_ONLY"));
	}

	@Test
	void coachSetsFormula() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		save(coach, client.getId(), valid(",\"bmrFormula\":\"CUNNINGHAM\"")).andExpect(status().isCreated())
			.andExpect(jsonPath("$.bmrFormula").value("CUNNINGHAM"));
		save(client, client.getId(), valid("")).andExpect(status().isOk())
			.andExpect(jsonPath("$.bmrFormula").value("CUNNINGHAM"));
		save(coach, client.getId(), valid("")).andExpect(status().isOk())
			.andExpect(jsonPath("$.bmrFormula").value("CUNNINGHAM"));
	}

	@Test
	void pausedCoachCannotWrite() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.PAUSED);
		save(coach, client.getId(), valid("")).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("CLIENT_NOT_FOUND"));
	}

	@Test
	void pausedCoachCanRead() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.PAUSED);
		save(client, client.getId(), valid("")).andExpect(status().isCreated());
		read(coach, client.getId()).andExpect(status().isOk());
	}

	@Test
	void adminAndUnrelatedCoachGet404() throws Exception {
		AppUser admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "a@x.test");
		AppUser unrelated = coach("u@x.test");
		AppUser client = client("cl@x.test");
		save(client, client.getId(), valid("")).andExpect(status().isCreated());
		for (AppUser caller : new AppUser[] { admin, unrelated }) {
			read(caller, client.getId()).andExpect(status().isNotFound())
				.andExpect(jsonPath("$.code").value("CLIENT_NOT_FOUND"));
			save(caller, client.getId(), valid("")).andExpect(status().isNotFound())
				.andExpect(jsonPath("$.code").value("CLIENT_NOT_FOUND"));
		}
	}

	@Test
	void requiredFields() throws Exception {
		AppUser client = client("cl@x.test");
		ResultActions result = save(client, client.getId(), "{}").andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("VALIDATION_FAILED"));
		for (String field : new String[] { "birthDate", "sex", "heightCm", "activityLevel" }) {
			result.andExpect(jsonPath("$.errors[?(@.field=='" + field + "')].code").value(hasItem("REQUIRED")));
		}
	}

	@Test
	void heightBounds() throws Exception {
		AppUser client = client("cl@x.test");
		for (String bad : new String[] { "99.9", "250.1" }) {
			save(client, client.getId(), body("1990-05-20", bad, "")).andExpect(status().isBadRequest())
				.andExpect(jsonPath("$.errors[?(@.field=='heightCm')].code").value(hasItem("OUT_OF_RANGE")));
		}
		for (String ok : new String[] { "100.0", "250.0" }) {
			save(client, client.getId(), body("1990-05-20", ok, "")).andExpect(status().is2xxSuccessful());
		}
	}

	@Test
	void ageBoundaries() throws Exception {
		AppUser client = client("cl@x.test");
		save(client, client.getId(), body(TODAY.minusYears(14).toString(), "170", "")).andExpect(status().is2xxSuccessful());
		save(client, client.getId(), body(TODAY.minusYears(14).plusDays(1).toString(), "170", ""))
			.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[?(@.field=='birthDate')].code").value(hasItem("OUT_OF_RANGE")));
		save(client, client.getId(), body(TODAY.minusYears(100).toString(), "170", ""))
			.andExpect(status().is2xxSuccessful());
		save(client, client.getId(), body(TODAY.minusYears(100).minusDays(1).toString(), "170", ""))
			.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[?(@.field=='birthDate')].code").value(hasItem("OUT_OF_RANGE")));
	}


	@Test
	void birthDateAcceptsDateTimeShape() throws Exception {
		AppUser client = client("cl@x.test");
		save(client, client.getId(), body("1990-05-10T00:00:00.000", "170", "")).andExpect(status().isCreated())
			.andExpect(jsonPath("$.birthDate").value("1990-05-10"));
	}

	@Test
	void roundedHeightIsValidated() throws Exception {
		AppUser client = client("cl@x.test");
		save(client, client.getId(), body("1990-05-20", "99.95", "")).andExpect(status().isCreated())
			.andExpect(jsonPath("$.heightCm").value(100.0));
		save(client, client.getId(), body("1990-05-20", "250.04", "")).andExpect(status().isOk())
			.andExpect(jsonPath("$.heightCm").value(250.0));
	}

	@Test
	void ageBoundsUseTheClientsOwnDate() throws Exception {
		AppUser client = client("cl@x.test");
		clock.set(Instant.parse("2026-01-15T23:30:00Z"));
		save(client, client.getId(), body("2012-01-16", "170", "")).andExpect(status().isCreated());
	}

	@Test
	void profileSavesAreAudited() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		save(client, client.getId(), valid("")).andExpect(status().isCreated());
		clock.advance(Duration.ofSeconds(1));
		save(coach, client.getId(), body("1990-05-20", "172", "").replace("MODERATE", "ACTIVE"))
			.andExpect(status().isOk());
		List<AuditRow> rows = auditRows.all();
		assertThat(rows).hasSize(2);
		assertThat(rows).allSatisfy(r -> {
			assertThat(r.entityType()).isEqualTo("client_profile");
			assertThat(r.entityId()).isEqualTo(client.getId());
			assertThat(r.subjectUserId()).isEqualTo(client.getId());
		});
		assertThat(rows.get(0).action()).isEqualTo("CREATE");
		assertThat(rows.get(0).actorUserId()).isEqualTo(client.getId());
		assertThat(rows.get(0).details()).isNull();
		assertThat(rows.get(1).action()).isEqualTo("UPDATE");
		assertThat(rows.get(1).actorUserId()).isEqualTo(coach.getId());
		assertThat(rows.get(1).details()).isEqualTo(Map.of("fields", List.of("heightCm", "activityLevel")));
	}

	@Test
	void rejectedProfileSaveIsNotAudited() throws Exception {
		AppUser client = client("cl@x.test");
		save(client, client.getId(), body("1990-05-20", "999", "")).andExpect(status().isBadRequest());
		assertThat(auditRows.all()).isEmpty();
	}

}
