package com.anafitlab.backend.admin;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;
import java.util.Map;
import java.util.concurrent.atomic.AtomicReference;

import javax.sql.DataSource;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.ConnectionCallback;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.auth.service.RefreshTokenService;
import com.anafitlab.backend.auth.service.TwoFactorCrypto;
import com.anafitlab.backend.auth.service.TwoFactorService;
import com.anafitlab.backend.auth.util.Totp;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.support.AuditRows;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.MutableClock;
import com.anafitlab.backend.support.RowLockRace;
import com.anafitlab.backend.support.TestFixtures;

import tools.jackson.databind.json.JsonMapper;

/** Runs deploy/reset-two-factor.sql, the way back in for an admin who lost the phone and the backup codes. */
class ResetTwoFactorScriptTest extends IntegrationTestBase {

	private static final Path SCRIPT = Path.of("../deploy/reset-two-factor.sql");

	private static final String EMAIL = "admin@x.test";

	private static final String OTHER_EMAIL = "second@x.test";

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
	TwoFactorService twoFactor;

	@Autowired
	TwoFactorCrypto crypto;

	/** As reset-two-factor.sh does it: the email in a session setting, then the script on the same connection. */
	private void reset(String email) throws IOException {
		String script = Files.readString(SCRIPT);
		jdbc.execute((ConnectionCallback<Void>) connection -> {
			try {
				setEmail(connection, email);
				try (var statement = connection.createStatement()) {
					statement.execute(script);
				}
			}
			finally {
				// the connection goes back to the pool
				try (var statement = connection.createStatement()) {
					statement.execute("RESET anafitlab.two_factor_email");
				}
			}
			return null;
		});
	}

	private static void setEmail(Connection connection, String email) throws SQLException {
		try (var statement = connection.prepareStatement("SELECT set_config('anafitlab.two_factor_email', ?, false)")) {
			statement.setString(1, email);
			statement.execute();
		}
	}

	private AppUser admin(String email) {
		return fixtures.user(Role.ADMIN, UserStatus.ACTIVE, email);
	}

	/** Turns two-factor login on as the app does. @return the refresh token of the session that did it */
	private String protect(AppUser user) {
		CurrentUser current = new CurrentUser(user.getId(), user.getRole());
		String session = refreshTokens.startFamily(user).raw();
		twoFactor.setUp(current, TestFixtures.PASSWORD);
		byte[] key = crypto.decrypt(jdbc.queryForObject(
				"SELECT secret_encrypted FROM user_two_factor WHERE user_id = ?", String.class, user.getId()),
				user.getId());
		twoFactor.confirm(current, Totp.code(key, Totp.step(clock.instant())), session);
		return session;
	}

	private void signIn(String email, int expectedStatus) throws Exception {
		String body = json.writeValueAsString(Map.of("email", email, "password", TestFixtures.PASSWORD));
		mockMvc.perform(post("/api/v1/auth/login").contentType(MediaType.APPLICATION_JSON).content(body))
				.andExpect(status().is(expectedStatus));
	}

	private void refresh(String token, int expectedStatus) throws Exception {
		mockMvc.perform(post("/api/v1/auth/refresh").contentType(MediaType.APPLICATION_JSON)
				.content(json.writeValueAsString(Map.of("refreshToken", token))))
				.andExpect(status().is(expectedStatus));
	}

	private int count(String table, String where, AppUser user) {
		return jdbc.queryForObject("SELECT count(*) FROM " + table + " WHERE " + where, Integer.class, user.getId());
	}

	/** Everything the script may write, so that a refusal can be shown to change none of it. */
	private List<List<Map<String, Object>>> database() {
		return List.of(jdbc.queryForList("SELECT * FROM user_two_factor ORDER BY id"),
				jdbc.queryForList("SELECT * FROM two_factor_backup_code ORDER BY id"),
				jdbc.queryForList("SELECT * FROM refresh_token ORDER BY id"),
				jdbc.queryForList("SELECT * FROM audit_log ORDER BY id"));
	}

	private void assertRefused(String email, String reason) {
		List<List<Map<String, Object>>> before = database();

		assertThatThrownBy(() -> reset(email)).rootCause().hasMessageContaining(reason);

		assertThat(database()).isEqualTo(before);
	}

	@Test
	void turnsItOffForThatAccountOnly() throws Exception {
		AppUser admin = admin(EMAIL);
		AppUser other = admin(OTHER_EMAIL);
		String session = protect(admin);
		String otherSession = protect(other);
		signIn(EMAIL, 403);
		jdbc.update("DELETE FROM audit_log");

		reset("Admin@X.test");

		assertThat(count("user_two_factor", "user_id = ?", admin)).isZero();
		assertThat(count("two_factor_backup_code", "user_id = ?", admin)).isZero();
		assertThat(count("refresh_token", "user_id = ? AND revoked_at IS NULL", admin)).isZero();
		assertThat(audit.all()).singleElement().satisfies(row -> {
			assertThat(row.actorUserId()).isNull();
			assertThat(row.action()).isEqualTo("UPDATE");
			assertThat(row.entityType()).isEqualTo("app_user");
			assertThat(row.entityId()).isEqualTo(admin.getId());
			assertThat(row.subjectUserId()).isEqualTo(admin.getId());
			assertThat(row.ip()).isNull();
			assertThat(row.details()).isEqualTo(Map.of("reason", "TWO_FACTOR_OFF"));
		});
		refresh(session, 401);
		signIn(EMAIL, 200);

		assertThat(count("user_two_factor", "user_id = ? AND enabled_at IS NOT NULL", other)).isOne();
		assertThat(count("two_factor_backup_code", "user_id = ?", other)).isEqualTo(10);
		signIn(OTHER_EMAIL, 403);
		refresh(otherSession, 200);
	}

	@Test
	void refusesAnUnknownEmail() {
		protect(admin(EMAIL));

		assertRefused("nobody@x.test", "No account has this email");
	}

	@Test
	void refusesAnAccountThatNeverTurnedItOn() {
		refreshTokens.startFamily(admin(EMAIL));

		assertRefused(EMAIL, "Two-factor login is not on for this account");
	}

	/** A key that was never confirmed does not apply to sign-in, so it counts as off and stays. */
	@Test
	void refusesAnUnconfirmedSetup() {
		AppUser admin = admin(EMAIL);
		refreshTokens.startFamily(admin);
		twoFactor.setUp(new CurrentUser(admin.getId(), Role.ADMIN), TestFixtures.PASSWORD);

		assertRefused(EMAIL, "Two-factor login is not on for this account");

		assertThat(count("user_two_factor", "user_id = ?", admin)).isOne();
	}

	/** The app's order (TwoFactorService): the other one would deadlock against a password reset. */
	@Test
	void locksTheUserBeforeTheKey() throws Exception {
		AppUser admin = admin(EMAIL);
		protect(admin);

		Throwable failure = RowLockRace.run(dataSource, "SELECT 1 FROM app_user WHERE id = ? FOR NO KEY UPDATE",
				"SELECT 1 FROM user_two_factor WHERE user_id = ? FOR UPDATE NOWAIT", admin.getId(), () -> {
					try {
						reset(EMAIL);
					}
					catch (IOException e) {
						throw new java.io.UncheckedIOException(e);
					}
				});

		assertThat(failure).isNull();
		assertThat(count("user_two_factor", "user_id = ?", admin)).isZero();
	}

	/** The token a refresh is about to store must not escape the script's revoke. */
	@Test
	void aRefreshRacingWithItLeavesNoSession() throws Exception {
		AppUser admin = admin(EMAIL);
		String session = protect(admin);
		AtomicReference<String> rotated = new AtomicReference<>();

		assertThat(RowLockRace.runInOrder(dataSource, "SELECT 1 FROM refresh_token WHERE user_id = ? FOR UPDATE",
				admin.getId(), () -> rotated.set(refreshTokens.rotate(session).next().raw()), () -> {
					try {
						reset(EMAIL);
					}
					catch (IOException e) {
						throw new java.io.UncheckedIOException(e);
					}
				})).containsOnlyNulls();

		refresh(rotated.get(), 401);
	}

}
