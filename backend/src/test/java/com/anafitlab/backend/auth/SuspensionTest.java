package com.anafitlab.backend.auth;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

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

import com.anafitlab.backend.auth.dto.LoginRequest;
import com.anafitlab.backend.auth.entity.ActionTokenPurpose;
import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.auth.service.AccountService;
import com.anafitlab.backend.auth.service.ActionTokenService;
import com.anafitlab.backend.auth.service.AuthService;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.RowLockRace;
import com.anafitlab.backend.support.TestFixtures;
import tools.jackson.databind.json.JsonMapper;

/** A suspension applies to tokens already issued, and a write racing with it never restores the old status. */
class SuspensionTest extends IntegrationTestBase {

	private static final String EMAIL = "coach@x.test";
	private static final String LOCK_USER = "SELECT 1 FROM app_user WHERE id = ? FOR UPDATE";
	private static final String SUSPEND = "UPDATE app_user SET status = 'SUSPENDED' WHERE id = ?";

	@Autowired
	MockMvc mockMvc;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	JdbcTemplate jdbc;

	@Autowired
	DataSource dataSource;

	@Autowired
	JsonMapper json;

	@Autowired
	AuthService auth;

	@Autowired
	AccountService accounts;

	@Autowired
	ActionTokenService actionTokens;

	private ResultActions me(String bearer) throws Exception {
		return mockMvc.perform(get("/api/v1/me").header(HttpHeaders.AUTHORIZATION, bearer));
	}

	private Throwable raceWithSuspension(AppUser user, Runnable contender) throws Exception {
		return RowLockRace.run(dataSource, LOCK_USER, SUSPEND, user.getId(), contender);
	}

	private String column(String name, UUID userId) {
		return jdbc.queryForObject("SELECT " + name + " FROM app_user WHERE id = ?", String.class, userId);
	}

	@Test
	void tokenIssuedBeforeSuspensionIsRefused() throws Exception {
		AppUser user = fixtures.user(Role.COACH, UserStatus.ACTIVE, EMAIL);
		String bearer = fixtures.bearer(user);
		me(bearer).andExpect(status().isOk());

		jdbc.update(SUSPEND, user.getId());

		me(bearer).andExpect(status().isUnauthorized());
	}

	@Test
	void tokenWorksAgainAfterReactivation() throws Exception {
		AppUser user = fixtures.user(Role.COACH, UserStatus.ACTIVE, EMAIL);
		String bearer = fixtures.bearer(user);
		jdbc.update(SUSPEND, user.getId());
		me(bearer).andExpect(status().isUnauthorized());

		jdbc.update("UPDATE app_user SET status = 'ACTIVE' WHERE id = ?", user.getId());

		me(bearer).andExpect(status().isOk());
	}

	@Test
	void publicRoutesIgnoreASuspendedToken() throws Exception {
		AppUser suspended = fixtures.user(Role.COACH, UserStatus.SUSPENDED, EMAIL);
		fixtures.user(Role.COACH, UserStatus.ACTIVE, "other@x.test");

		mockMvc.perform(post("/api/v1/auth/login").header(HttpHeaders.AUTHORIZATION, fixtures.bearer(suspended))
				.contentType(MediaType.APPLICATION_JSON)
				.content(json.writeValueAsString(Map.of("email", "other@x.test", "password", TestFixtures.PASSWORD))))
				.andExpect(status().isOk());
	}

	@Test
	void loginDoesNotUndoAConcurrentSuspension() throws Exception {
		AppUser user = fixtures.user(Role.COACH, UserStatus.ACTIVE, EMAIL);

		Throwable outcome = raceWithSuspension(user,
				() -> auth.login(new LoginRequest(EMAIL, TestFixtures.PASSWORD), "10.0.0.1"));

		assertThat(outcome).isNull();
		assertThat(column("status", user.getId())).isEqualTo("SUSPENDED");
		assertThat(column("last_login_at", user.getId())).isNotNull();
	}

	@Test
	void verifyEmailDoesNotUndoAConcurrentSuspension() throws Exception {
		AppUser user = fixtures.user(Role.COACH, UserStatus.PENDING, EMAIL);
		String token = actionTokens.issue(user, ActionTokenPurpose.EMAIL_VERIFICATION);

		Throwable outcome = raceWithSuspension(user, () -> accounts.verifyEmail(token));

		assertThat(outcome).isNull();
		assertThat(column("status", user.getId())).isEqualTo("SUSPENDED");
		assertThat(column("email_verified_at", user.getId())).isNotNull();
	}

	@Test
	void passwordResetDoesNotUndoAConcurrentSuspension() throws Exception {
		AppUser user = fixtures.user(Role.COACH, UserStatus.ACTIVE, EMAIL);
		String token = actionTokens.issue(user, ActionTokenPurpose.PASSWORD_RESET);
		String hashBefore = column("password_hash", user.getId());

		Throwable outcome = raceWithSuspension(user, () -> accounts.confirmPasswordReset(token, "brand-new-pass-9"));

		assertThat(column("status", user.getId())).isEqualTo("SUSPENDED");
		assertThat(column("password_hash", user.getId())).isEqualTo(hashBefore);
		assertThat(outcome).isInstanceOfSatisfying(ApiException.class,
				e -> assertThat(e.code()).isEqualTo("ACCOUNT_SUSPENDED"));
	}

}
