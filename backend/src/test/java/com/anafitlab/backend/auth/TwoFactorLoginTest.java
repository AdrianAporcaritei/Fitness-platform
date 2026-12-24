package com.anafitlab.backend.auth;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.sql.Timestamp;
import java.time.Duration;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.atomic.AtomicReference;
import java.util.stream.LongStream;

import javax.sql.DataSource;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.ResultMatcher;

import com.anafitlab.backend.auth.dto.LoginRequest;
import com.anafitlab.backend.auth.dto.PasswordResetConfirmRequest;
import com.anafitlab.backend.auth.entity.ActionTokenPurpose;
import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.auth.service.ActionTokenService;
import com.anafitlab.backend.auth.service.RefreshTokenService;
import com.anafitlab.backend.auth.service.TwoFactorCrypto;
import com.anafitlab.backend.auth.service.TwoFactorService;
import com.anafitlab.backend.auth.util.Totp;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.support.AuditRows;
import com.anafitlab.backend.support.AuditRows.AuditRow;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.MutableClock;
import com.anafitlab.backend.support.RowLockRace;
import com.anafitlab.backend.support.TestFixtures;

import tools.jackson.databind.json.JsonMapper;

/** Sign-in and password reset of an account with two-factor login on (decision #63). */
class TwoFactorLoginTest extends IntegrationTestBase {

	private static final String EMAIL = "admin@x.test";

	private static final String PASSWORD = TestFixtures.PASSWORD;

	private static final String NEW_PASSWORD = "brand-new-pass-9";

	private static final String LOCK_USER = "SELECT 1 FROM app_user WHERE id = ? FOR UPDATE";

	private static final String LOCK_SESSIONS = "SELECT 1 FROM refresh_token WHERE user_id = ? FOR UPDATE";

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
	AuditRows audit;

	@Autowired
	MutableClock clock;

	@Autowired
	RefreshTokenService refreshTokens;

	@Autowired
	ActionTokenService actionTokens;

	@Autowired
	TwoFactorCrypto crypto;

	@Autowired
	TwoFactorService twoFactor;

	private AppUser admin;

	private CurrentUser current;

	/** The session that turned two-factor login on. */
	private String session;

	private List<String> backupCodes;

	@BeforeEach
	void turnOn() {
		admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, EMAIL);
		current = new CurrentUser(admin.getId(), Role.ADMIN);
		session = refreshTokens.startFamily(admin).raw();
		twoFactor.setUp(current, PASSWORD);
		backupCodes = twoFactor.confirm(current, code(), session);
		jdbc.update("DELETE FROM audit_log");
	}

	// --- requests ---------------------------------------------------------

	private ResultActions postJson(String path, Map<String, String> body) throws Exception {
		return mockMvc.perform(post("/api/v1" + path).contentType(MediaType.APPLICATION_JSON)
				.content(json.writeValueAsString(body)));
	}

	/** A null code is left out. */
	private ResultActions login(String email, String password, String code) throws Exception {
		Map<String, String> body = new HashMap<>(Map.of("email", email, "password", password));
		if (code != null) {
			body.put("code", code);
		}
		return postJson("/auth/login", body);
	}

	private ResultActions login(String code) throws Exception {
		return login(EMAIL, PASSWORD, code);
	}

	/** A null code is left out. */
	private ResultActions reset(String token, String code) throws Exception {
		Map<String, String> body = new HashMap<>(Map.of("token", token, "newPassword", NEW_PASSWORD));
		if (code != null) {
			body.put("code", code);
		}
		return postJson("/auth/password-reset/confirm", body);
	}

	private ResultActions refresh(String token) throws Exception {
		return postJson("/auth/refresh", Map.of("refreshToken", token));
	}

	private String resetToken() {
		return actionTokens.issue(admin, ActionTokenPurpose.PASSWORD_RESET);
	}

	// --- codes ------------------------------------------------------------

	private byte[] key() {
		return crypto.decrypt(jdbc.queryForObject("SELECT secret_encrypted FROM user_two_factor WHERE user_id = ?",
				String.class, admin.getId()), admin.getId());
	}

	private String code() {
		return Totp.code(key(), Totp.step(clock.instant()));
	}

	private String nextCode() {
		clock.advance(Duration.ofSeconds(30));
		return code();
	}

	/** Not the code of any period the server could accept. */
	private String wrongCode() {
		long now = Totp.step(clock.instant());
		List<String> valid = LongStream.rangeClosed(now - 1, now + 1).mapToObj(step -> Totp.code(key(), step)).toList();
		return List.of("000000", "111111", "222222", "333333").stream().filter(c -> !valid.contains(c)).findFirst()
				.orElseThrow();
	}

	// --- assertions -------------------------------------------------------

	private static ResultMatcher error(String code) {
		return jsonPath("$.code").value(code);
	}

	private int sessions() {
		return jdbc.queryForObject("SELECT count(*) FROM refresh_token WHERE user_id = ?", Integer.class,
				admin.getId());
	}

	private Timestamp lastLoginAt() {
		return jdbc.queryForObject("SELECT last_login_at FROM app_user WHERE id = ?", Timestamp.class, admin.getId());
	}

	/** Everything a password reset could touch, except the lock on it. */
	private List<Map<String, Object>> account() {
		return jdbc.queryForList("""
				SELECT u.password_hash, u.status, u.email_verified_at, u.last_login_at, u.updated_at, r.id AS session,
				       r.revoked_at, t.used_at
				FROM app_user u LEFT JOIN refresh_token r ON r.user_id = u.id
				LEFT JOIN user_action_token t ON t.user_id = u.id
				WHERE u.id = ? ORDER BY r.id, t.id""", admin.getId());
	}

	private List<String> auditActions() {
		return audit.all().stream().map(AuditRow::action).toList();
	}

	// --- sign-in ----------------------------------------------------------

	@Test
	void loginWithoutACodeAsksForIt() throws Exception {
		int before = sessions();

		login(null).andExpect(status().isForbidden()).andExpect(error("TWO_FACTOR_REQUIRED"))
				.andExpect(jsonPath("$.accessToken").doesNotExist());
		login(" ").andExpect(status().isForbidden()).andExpect(error("TWO_FACTOR_REQUIRED"));

		assertThat(sessions()).isEqualTo(before);
		assertThat(audit.all()).isEmpty();
		assertThat(lastLoginAt()).isNull();
	}

	@Test
	void loginWithTheCodeSignsIn() throws Exception {
		String body = login(nextCode()).andExpect(status().isOk()).andExpect(jsonPath("$.user.email").value(EMAIL))
				.andReturn().getResponse().getContentAsString();

		refresh(json.readTree(body).get("refreshToken").asString()).andExpect(status().isOk());
		assertThat(auditActions()).containsExactly("LOGIN");
		assertThat(lastLoginAt()).isNotNull();
	}

	@Test
	void aUsedCodeDoesNotSignInAgain() throws Exception {
		String code = nextCode();
		login(code).andExpect(status().isOk());

		login(code).andExpect(status().isBadRequest()).andExpect(error("INVALID_TWO_FACTOR_CODE"));
	}

	@Test
	void loginWithABackupCodeWorksOnce() throws Exception {
		String backupCode = backupCodes.get(0);

		login(backupCode).andExpect(status().isOk());

		login(backupCode).andExpect(status().isBadRequest()).andExpect(error("INVALID_TWO_FACTOR_CODE"));
		assertThat(twoFactor.state(current).backupCodesLeft()).isEqualTo(9);
	}

	@Test
	void wrongPasswordNeverMentionsTwoFactor() throws Exception {
		String code = nextCode();
		for (String sent : new String[] { null, code, wrongCode() }) {
			login(EMAIL, "wrong-password-1", sent).andExpect(status().isUnauthorized())
					.andExpect(error("INVALID_CREDENTIALS"));
		}

		// The code sent along with a wrong password was not used up.
		login(code).andExpect(status().isOk());
	}

	@Test
	void wrongCodeIsAuditedAndLimited() throws Exception {
		int before = sessions();
		for (int i = 0; i < 5; i++) {
			login(wrongCode()).andExpect(status().isBadRequest()).andExpect(error("INVALID_TWO_FACTOR_CODE"));
		}
		login(nextCode()).andExpect(status().isTooManyRequests()).andExpect(header().exists("Retry-After"));

		assertThat(audit.all()).hasSize(5).allSatisfy(row -> {
			assertThat(row.action()).isEqualTo("LOGIN_FAILED");
			assertThat(row.actorUserId()).isNull();
			assertThat(row.entityId()).isEqualTo(admin.getId());
			assertThat(row.subjectUserId()).isEqualTo(admin.getId());
			assertThat(row.details()).isEqualTo(Map.of("reason", "INVALID_TWO_FACTOR_CODE"));
		});
		assertThat(sessions()).isEqualTo(before);
		assertThat(lastLoginAt()).isNull();

		clock.advance(Duration.ofMinutes(15));
		login(code()).andExpect(status().isOk());
	}

	@Test
	void askingForTheCodeCostsNoAttempt() throws Exception {
		for (int i = 0; i < 10; i++) {
			login(null).andExpect(status().isForbidden()).andExpect(error("TWO_FACTOR_REQUIRED"));
		}

		login(nextCode()).andExpect(status().isOk());
	}

	@Test
	void suspendedIsToldSoFirst() throws Exception {
		jdbc.update("UPDATE app_user SET status = 'SUSPENDED' WHERE id = ?", admin.getId());

		login(null).andExpect(status().isForbidden()).andExpect(error("ACCOUNT_SUSPENDED"));
		login(nextCode()).andExpect(status().isForbidden()).andExpect(error("ACCOUNT_SUSPENDED"));
	}

	@Test
	void aCoachIsNotAsked() throws Exception {
		fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach@x.test");

		login("coach@x.test", PASSWORD, null).andExpect(status().isOk());
		login("coach@x.test", PASSWORD, "123456").andExpect(status().isOk());
	}

	@Test
	void anExistingSessionKeepsRefreshing() throws Exception {
		refresh(session).andExpect(status().isOk());
	}

	/** The app sends {@code "code": null} when it has no code. */
	@Test
	void aNullCodeCountsAsMissing() throws Exception {
		fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach@x.test");
		Map<String, String> login = new HashMap<>(Map.of("email", EMAIL, "password", PASSWORD));
		login.put("code", null);
		Map<String, String> reset = new HashMap<>(Map.of("token", resetToken(), "newPassword", NEW_PASSWORD));
		reset.put("code", null);

		postJson("/auth/login", login).andExpect(status().isForbidden()).andExpect(error("TWO_FACTOR_REQUIRED"));
		postJson("/auth/password-reset/confirm", reset).andExpect(status().isForbidden())
				.andExpect(error("TWO_FACTOR_REQUIRED"));
		login.put("email", "coach@x.test");
		postJson("/auth/login", login).andExpect(status().isOk());
	}

	// --- password reset ---------------------------------------------------

	@Test
	void resetWithoutACodeChangesNothing() throws Exception {
		String token = resetToken();
		List<Map<String, Object>> before = account();

		reset(token, null).andExpect(status().isForbidden()).andExpect(error("TWO_FACTOR_REQUIRED"));

		assertThat(account()).isEqualTo(before);
		assertThat(audit.all()).isEmpty();
		login(nextCode()).andExpect(status().isOk());
		reset(token, nextCode()).andExpect(status().isOk()).andExpect(jsonPath("$.user.email").value(EMAIL));
		login(EMAIL, PASSWORD, null).andExpect(status().isUnauthorized());
		login(EMAIL, NEW_PASSWORD, nextCode()).andExpect(status().isOk());
	}

	@Test
	void resetWithAWrongCodeChangesNothing() throws Exception {
		String token = resetToken();
		List<Map<String, Object>> before = account();

		reset(token, wrongCode()).andExpect(status().isBadRequest()).andExpect(error("INVALID_TWO_FACTOR_CODE"));

		assertThat(account()).isEqualTo(before);
		reset(token, backupCodes.get(0)).andExpect(status().isOk());
		reset(token, backupCodes.get(1)).andExpect(status().isBadRequest()).andExpect(error("INVALID_TOKEN"));
	}

	@Test
	void resetSharesTheLimitOfWrongCodes() throws Exception {
		String token = resetToken();
		for (int i = 0; i < 5; i++) {
			login(wrongCode()).andExpect(status().isBadRequest());
		}
		List<Map<String, Object>> before = account();

		reset(token, nextCode()).andExpect(status().isTooManyRequests()).andExpect(header().exists("Retry-After"));

		assertThat(account()).isEqualTo(before);
	}

	// --- requests ---------------------------------------------------------

	@Test
	void aTooLongCodeIsRejected() throws Exception {
		String tooLong = "1".repeat(21);
		login(tooLong).andExpect(status().isBadRequest()).andExpect(jsonPath("$.errors[0].field").value("code"))
				.andExpect(jsonPath("$.errors[0].code").value("TOO_LONG"));
		reset(resetToken(), tooLong).andExpect(status().isBadRequest())
				.andExpect(jsonPath("$.errors[0].field").value("code"))
				.andExpect(jsonPath("$.errors[0].code").value("TOO_LONG"));
	}

	@Test
	void secretsAreLeftOutOfToString() {
		assertThat(List.of(new LoginRequest(EMAIL, "s3cret", "s3cret"),
				new PasswordResetConfirmRequest("s3cret", "s3cret", "s3cret")).toString()).doesNotContain("s3cret");
	}

	// --- races ------------------------------------------------------------

	/** Stores the response status; an exception ends up in the outcome of the race. */
	private interface Request {

		ResultActions send() throws Exception;

	}

	private static Runnable storing(AtomicReference<Integer> status, Request request) {
		return () -> {
			try {
				status.set(request.send().andReturn().getResponse().getStatus());
			}
			catch (Exception e) {
				throw new IllegalStateException(e);
			}
		};
	}

	/**
	 * The reset gets the user row first, then needs the two-factor row. A login that held the two-factor row while
	 * waiting for the user row would be a deadlock.
	 */
	@Test
	void aLoginAndAResetAtOnceBothFinish() throws Exception {
		String token = resetToken();
		String code = nextCode();
		AtomicReference<Integer> reset = new AtomicReference<>();
		AtomicReference<Integer> login = new AtomicReference<>();

		assertThat(RowLockRace.runInOrder(dataSource, LOCK_USER, admin.getId(),
				storing(reset, () -> reset(token, backupCodes.get(0))),
				storing(login, () -> login(code)))).containsOnlyNulls();

		assertThat(List.of(reset.get(), login.get())).containsExactly(200, 200);
	}

	/** The login found two-factor login off; turning it on waits for it and then closes its session. */
	@Test
	void aLoginRacingWithTurningItOnLeavesNoSession() throws Exception {
		twoFactor.disable(current, PASSWORD, nextCode());
		twoFactor.setUp(current, PASSWORD);
		String code = code();
		AtomicReference<Integer> login = new AtomicReference<>();

		assertThat(RowLockRace.runInOrder(dataSource, LOCK_USER, admin.getId(), storing(login, () -> login(null)),
				() -> twoFactor.confirm(current, code, session))).containsOnlyNulls();

		assertThat(login.get()).isEqualTo(200);
		assertThat(jdbc.queryForObject("SELECT count(*) FROM refresh_token WHERE user_id = ? AND revoked_at IS NULL",
				Integer.class, admin.getId())).isOne();
		refresh(session).andExpect(status().isOk());
	}

	/** Rotates the token while {@code revoke} runs, the refresh first. @return the token the refresh got */
	private String refreshRacingWith(String token, Runnable revoke) throws Exception {
		AtomicReference<String> rotated = new AtomicReference<>();

		assertThat(RowLockRace.runInOrder(dataSource, LOCK_SESSIONS, admin.getId(),
				() -> rotated.set(refreshTokens.rotate(token).next().raw()), revoke)).containsOnlyNulls();

		return rotated.get();
	}

	/** The token a refresh is about to store must not escape the revoke. */
	@Test
	void aRefreshRacingWithTurningItOnLeavesNoSession() throws Exception {
		twoFactor.disable(current, PASSWORD, nextCode());
		String other = refreshTokens.startFamily(admin).raw();
		twoFactor.setUp(current, PASSWORD);
		String code = code();

		String rotated = refreshRacingWith(other, () -> twoFactor.confirm(current, code, session));

		refresh(rotated).andExpect(status().isUnauthorized()).andExpect(error("INVALID_REFRESH_TOKEN"));
		refresh(session).andExpect(status().isOk());
	}

	@Test
	void aRefreshRacingWithAResetLeavesNoSession() throws Exception {
		String token = resetToken();
		String code = nextCode();
		AtomicReference<Integer> reset = new AtomicReference<>();

		String rotated = refreshRacingWith(session, storing(reset, () -> reset(token, code)));

		assertThat(reset.get()).isEqualTo(200);
		refresh(rotated).andExpect(status().isUnauthorized()).andExpect(error("INVALID_REFRESH_TOKEN"));
	}

}
