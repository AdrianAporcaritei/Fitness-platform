package com.anafitlab.backend.auth;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.ConsentType;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.auth.service.ConsentService;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.TestFixtures;
import tools.jackson.databind.json.JsonMapper;

/** Acceptance of the legal texts at signup and later (decision #60). */
class LegalConsentTest extends IntegrationTestBase {

	private static final String VERSION = ConsentService.CURRENT_VERSION;

	@Autowired
	MockMvc mockMvc;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	JdbcTemplate jdbc;

	@Autowired
	JsonMapper json;

	private ResultActions send(String path, Object body, AppUser user) throws Exception {
		var request = post("/api/v1" + path).contentType(MediaType.APPLICATION_JSON)
			.content(json.writeValueAsString(body));
		if (user != null) {
			request.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(user));
		}
		return mockMvc.perform(request);
	}

	private ResultActions fetch(String path, AppUser user) throws Exception {
		return mockMvc.perform(get("/api/v1" + path).header(HttpHeaders.AUTHORIZATION, fixtures.bearer(user)));
	}

	private static Map<String, Object> consent(String version, boolean terms, boolean healthData) {
		return Map.of("version", version, "terms", terms, "healthData", healthData);
	}

	private Map<String, Object> signupBody(String email, Map<String, Object> consent) {
		Map<String, Object> body = new HashMap<>(Map.of("email", email, "password", TestFixtures.PASSWORD, "firstName",
				"Ana", "lastName", "Pop", "locale", "ro", "timezone", "Europe/Bucharest"));
		if (consent != null) {
			body.put("consent", consent);
		}
		return body;
	}

	private String inviteCode() throws Exception {
		AppUser coach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach@x.test");
		String body = send("/coach/clients", Map.of("name", "Dan", "email", "dan@x.test"), coach)
			.andExpect(status().isCreated()).andReturn().getResponse().getContentAsString();
		return json.readTree(body).get("code").asString();
	}

	private List<String> accepted(String email) {
		return jdbc.queryForList("""
				SELECT c.type || ' ' || c.version || ' ' || c.locale FROM user_consent c
				JOIN app_user u ON u.id = c.user_id WHERE u.email = ? ORDER BY 1""", String.class, email);
	}

	private AppUser oldUser(Role role) {
		return fixtures.userWithoutConsent(role, UserStatus.ACTIVE, "old@x.test", "Old", "User");
	}

	@Test
	void coachSignupRecordsTheTermsOnly() throws Exception {
		send("/auth/register/coach", signupBody("c@x.test", consent(VERSION, true, true)), null)
			.andExpect(status().isCreated())
			.andExpect(jsonPath("$.user.consentRequired").value(false));
		assertThat(accepted("c@x.test")).containsExactly("TERMS " + VERSION + " ro");
	}

	@Test
	void clientSignupRecordsBoth() throws Exception {
		Map<String, Object> body = signupBody("dan@x.test", consent(VERSION, true, true));
		body.put("code", inviteCode());
		send("/auth/register/client", body, null).andExpect(status().isCreated())
			.andExpect(jsonPath("$.user.consentRequired").value(false));
		assertThat(accepted("dan@x.test")).containsExactly("HEALTH_DATA " + VERSION + " ro",
				"TERMS " + VERSION + " ro");
	}

	@Test
	void clientSignupWithoutHealthConsentCreatesNothingAndKeepsTheInvite() throws Exception {
		Map<String, Object> body = signupBody("dan@x.test", consent(VERSION, true, false));
		body.put("code", inviteCode());
		send("/auth/register/client", body, null).andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("CONSENT_REQUIRED"));
		assertThat(jdbc.queryForObject("SELECT count(*) FROM app_user WHERE email = 'dan@x.test'", Integer.class))
			.isZero();
		assertThat(jdbc.queryForObject("SELECT status FROM coach_invite", String.class)).isEqualTo("PENDING");
	}

	@Test
	void coachSignupNeedsTheTermsInTheCurrentVersion() throws Exception {
		send("/auth/register/coach", signupBody("c@x.test", null), null).andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[0].field").value("consent"))
			.andExpect(jsonPath("$.errors[0].code").value("REQUIRED"));
		send("/auth/register/coach", signupBody("c@x.test", consent(VERSION, false, true)), null)
			.andExpect(status().isBadRequest()).andExpect(jsonPath("$.code").value("CONSENT_REQUIRED"));
		send("/auth/register/coach", signupBody("c@x.test", consent("2020-01-01", true, true)), null)
			.andExpect(status().isConflict()).andExpect(jsonPath("$.code").value("CONSENT_OUTDATED"));
		assertThat(jdbc.queryForObject("SELECT count(*) FROM app_user", Integer.class)).isZero();
	}

	@Test
	void existingClientIsBlockedUntilBothAreAccepted() throws Exception {
		AppUser client = oldUser(Role.CLIENT);
		fetch("/me", client).andExpect(status().isOk()).andExpect(jsonPath("$.consentRequired").value(true));
		fetch("/conversations", client).andExpect(status().isForbidden())
			.andExpect(jsonPath("$.code").value("CONSENT_REQUIRED"));

		send("/me/consents", consent(VERSION, true, false), client).andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("CONSENT_REQUIRED"));
		fetch("/conversations", client).andExpect(status().isForbidden());

		send("/me/consents", consent(VERSION, true, true), client).andExpect(status().isOk())
			.andExpect(jsonPath("$.consentRequired").value(false));
		send("/me/consents", consent(VERSION, true, true), client).andExpect(status().isOk());
		fetch("/conversations", client).andExpect(status().isOk());
		assertThat(accepted("old@x.test")).hasSize(2);
	}

	@Test
	void acceptanceOfAnOlderVersionDoesNotCount() throws Exception {
		AppUser coach = oldUser(Role.COACH);
		fixtures.consent(coach, ConsentType.TERMS, "2020-01-01");
		fetch("/coach/clients", coach).andExpect(status().isForbidden())
			.andExpect(jsonPath("$.code").value("CONSENT_REQUIRED"));
		send("/me/consents", consent(VERSION, true, false), coach).andExpect(status().isOk());
		fetch("/coach/clients", coach).andExpect(status().isOk());
	}

	@Test
	void loginReportsMissingConsentAndTheAccountCanStillBeDeleted() throws Exception {
		AppUser client = oldUser(Role.CLIENT);
		send("/auth/login", Map.of("email", "old@x.test", "password", TestFixtures.PASSWORD), null)
			.andExpect(status().isOk()).andExpect(jsonPath("$.user.consentRequired").value(true));
		mockMvc.perform(delete("/api/v1/me")
			.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(client)).contentType(MediaType.APPLICATION_JSON)
			.content(json.writeValueAsString(Map.of("password", TestFixtures.PASSWORD))))
			.andExpect(status().isNoContent());
	}

	@Test
	void theEmailCanBeChangedWithoutTheCurrentConsent() throws Exception {
		AppUser client = oldUser(Role.CLIENT);
		send("/me/email-change", Map.of("newEmail", "new@x.test", "currentPassword", TestFixtures.PASSWORD), client)
			.andExpect(status().isNoContent());
		send("/me/email-change/resend", Map.of(), client).andExpect(status().isNoContent());
		mockMvc.perform(delete("/api/v1/me/email-change").header(HttpHeaders.AUTHORIZATION, fixtures.bearer(client)))
			.andExpect(status().isNoContent());
	}

	@Test
	void adminNeedsNoConsent() throws Exception {
		fetch("/me", oldUser(Role.ADMIN)).andExpect(jsonPath("$.consentRequired").value(false));
	}

	@Test
	void consentsNeedAuthentication() throws Exception {
		send("/me/consents", consent(VERSION, true, true), null).andExpect(status().isUnauthorized());
	}

}
