package com.anafitlab.backend.admin;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.util.List;
import java.util.Map;
import java.util.UUID;

import javax.sql.DataSource;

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
import com.anafitlab.backend.auth.service.CoachSignup;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.common.settings.AppSettings;
import com.anafitlab.backend.common.settings.SettingKey;
import com.anafitlab.backend.support.AuditRows;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.RowLockRace;
import com.anafitlab.backend.support.TestFixtures;

import tools.jackson.databind.json.JsonMapper;

class CoachSignupSwitchTest extends IntegrationTestBase {

	@Autowired
	MockMvc mockMvc;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	JdbcTemplate jdbc;

	@Autowired
	JsonMapper json;

	@Autowired
	AuditRows audit;

	@Autowired
	CoachSignup coachSignup;

	@Autowired
	DataSource dataSource;

	@Autowired
	AppSettings settings;

	private AppUser admin() {
		return fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "admin@x.test");
	}

	private ResultActions set(AppUser actor, String body) throws Exception {
		var request = put("/api/v1/admin/settings/coach-signup").contentType(MediaType.APPLICATION_JSON).content(body);
		if (actor != null) {
			request.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor));
		}
		return mockMvc.perform(request);
	}

	private void setEnabled(AppUser admin, boolean enabled) throws Exception {
		set(admin, "{\"enabled\":" + enabled + "}").andExpect(status().isOk())
				.andExpect(jsonPath("$.enabled").value(enabled));
	}

	private ResultActions coachSignup() throws Exception {
		String body = json.writeValueAsString(Map.of("email", "newcoach@x.test", "password", TestFixtures.PASSWORD,
				"firstName", "A", "lastName", "B", "locale", "en", "timezone", "Europe/Bucharest", "consent",
				TestFixtures.CONSENT));
		return mockMvc.perform(post("/api/v1/auth/register/coach").contentType(MediaType.APPLICATION_JSON).content(body));
	}

	private List<AuditRows.AuditRow> settingAudit() {
		return audit.all().stream().filter(row -> row.entityType().equals("app_setting")).toList();
	}

	private int settingRows() {
		return jdbc.queryForObject("SELECT count(*) FROM app_setting", Integer.class);
	}

	@Test
	void needsAdmin() throws Exception {
		set(null, "{\"enabled\":false}").andExpect(status().isUnauthorized());
		set(fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach@x.test"), "{\"enabled\":false}")
				.andExpect(status().isForbidden());
		set(fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "client@x.test"), "{\"enabled\":false}")
				.andExpect(status().isForbidden());

		assertThat(settingRows()).isZero();
	}

	@Test
	void missingValueIs400() throws Exception {
		set(admin(), "{}").andExpect(status().isBadRequest())
				.andExpect(jsonPath("$.errors[0].code").value("REQUIRED"));

		assertThat(settingRows()).isZero();
	}

	@Test
	void closingTakesEffectAtOnce() throws Exception {
		setEnabled(admin(), false);

		coachSignup().andExpect(status().isForbidden()).andExpect(jsonPath("$.code").value("COACH_SIGNUP_CLOSED"));
	}

	@Test
	void reopeningTakesEffectAtOnce() throws Exception {
		AppUser admin = admin();
		setEnabled(admin, false);
		setEnabled(admin, true);

		coachSignup().andExpect(status().isCreated());
		assertThat(settingRows()).isEqualTo(1);
	}

	@Test
	void clientSignupByInviteStillWorksWhenClosed() throws Exception {
		setEnabled(admin(), false);
		AppUser coach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach@x.test");
		String invitation = mockMvc.perform(post("/api/v1/coach/clients")
				.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(coach))
				.contentType(MediaType.APPLICATION_JSON)
				.content("{\"name\":\"Invitee\",\"email\":\"invitee@x.test\"}"))
				.andExpect(status().isCreated())
				.andReturn()
				.getResponse()
				.getContentAsString();
		String body = json.writeValueAsString(Map.of("code", json.readValue(invitation, Map.class).get("code"), "email",
				"invitee@x.test", "password", TestFixtures.PASSWORD, "firstName", "Ana", "lastName", "Client", "locale",
				"en", "timezone", "Europe/Bucharest", "consent", TestFixtures.CONSENT));

		mockMvc.perform(post("/api/v1/auth/register/client").contentType(MediaType.APPLICATION_JSON).content(body))
				.andExpect(status().isCreated());
	}

	@Test
	void changeIsAuditedOnce() throws Exception {
		AppUser admin = admin();
		setEnabled(admin, false);
		setEnabled(admin, false);

		UUID settingId = jdbc.queryForObject("SELECT id FROM app_setting", UUID.class);
		assertThat(jdbc.queryForObject("SELECT updated_by FROM app_setting", UUID.class)).isEqualTo(admin.getId());
		assertThat(settingAudit()).singleElement().satisfies(row -> {
			assertThat(row.action()).isEqualTo("UPDATE");
			assertThat(row.actorUserId()).isEqualTo(admin.getId());
			assertThat(row.subjectUserId()).isNull();
			assertThat(row.entityId()).isEqualTo(settingId);
			assertThat(row.details()).isEqualTo(Map.of("key", "COACH_SIGNUP_ENABLED", "enabled", false));
		});
	}

	@Test
	void settingTheCurrentValueWritesNothing() throws Exception {
		setEnabled(admin(), true);

		assertThat(settingRows()).isZero();
		assertThat(settingAudit()).isEmpty();
	}

	@Test
	void storingTheHeldValueAgainReturnsEmpty() {
		assertThat(settings.setBoolean(SettingKey.COACH_SIGNUP_ENABLED, false, null)).isPresent();

		assertThat(settings.setBoolean(SettingKey.COACH_SIGNUP_ENABLED, false, null)).isEmpty();
	}

	/**
	 * Both requests read "no row, so open" while another transaction's insert of that same value is still
	 * uncommitted, then write one after the other.
	 */
	@Test
	void overlappingSwitchesAreAuditedOnce() throws Exception {
		CurrentUser admin = new CurrentUser(admin().getId(), Role.ADMIN);
		Runnable close = () -> coachSignup.setEnabled(admin, false);

		List<Throwable> outcomes = RowLockRace.runAll(dataSource,
				"INSERT INTO app_setting (setting_key, value) VALUES (?, 'true')", "COACH_SIGNUP_ENABLED", close,
				close);

		assertThat(outcomes).containsOnlyNulls();
		assertThat(settingAudit()).hasSize(1);
		assertThat(coachSignup.isEnabled()).isFalse();
	}

}
