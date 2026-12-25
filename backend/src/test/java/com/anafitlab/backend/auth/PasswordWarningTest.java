package com.anafitlab.backend.auth;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Duration;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;

import com.anafitlab.backend.auth.dto.ChangePasswordRequest;
import com.anafitlab.backend.auth.entity.ActionTokenPurpose;
import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.auth.service.AccountService;
import com.anafitlab.backend.auth.service.ActionTokenService;
import com.anafitlab.backend.auth.service.EmailChangeService;
import com.anafitlab.backend.auth.service.PasswordWarnings;
import com.anafitlab.backend.auth.service.RefreshTokenService;
import com.anafitlab.backend.auth.service.TwoFactorCrypto;
import com.anafitlab.backend.auth.service.TwoFactorService;
import com.anafitlab.backend.auth.util.Totp;
import com.anafitlab.backend.common.mail.OutgoingEmail;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.MutableClock;
import com.anafitlab.backend.support.RecordingEmailSender;
import com.anafitlab.backend.support.TestFixtures;

import tools.jackson.databind.json.JsonMapper;

/** The email sent when the right password was entered but the second step was never completed (decision #64). */
class PasswordWarningTest extends IntegrationTestBase {

	private static final String EMAIL = "admin@x.test";

	private static final String PASSWORD = TestFixtures.PASSWORD;

	private static final String NEW_PASSWORD = "brand-new-pass-9";

	private static final String HOME = "203.0.113.7";

	private static final String ELSEWHERE = "198.51.100.9";

	@Autowired
	MockMvc mockMvc;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	JdbcTemplate jdbc;

	@Autowired
	JsonMapper json;

	@Autowired
	MutableClock clock;

	@Autowired
	RecordingEmailSender emails;

	@Autowired
	RefreshTokenService refreshTokens;

	@Autowired
	ActionTokenService actionTokens;

	@Autowired
	AccountService accounts;

	@Autowired
	EmailChangeService emailChanges;

	@Autowired
	TwoFactorCrypto crypto;

	@Autowired
	TwoFactorService twoFactor;

	@Autowired
	PasswordWarnings warnings;

	private AppUser admin;

	private CurrentUser current;

	private String session;

	@BeforeEach
	void turnOn() {
		admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, EMAIL);
		current = new CurrentUser(admin.getId(), Role.ADMIN);
		session = refreshTokens.startFamily(admin).raw();
		twoFactor.setUp(current, PASSWORD);
		twoFactor.confirm(current, code(), session);
		jdbc.update("UPDATE app_user SET locale = 'en', timezone = 'Europe/Bucharest' WHERE id = ?", admin.getId());
		emails.clear();
	}

	private int login(String email, String password, String code, String ip) throws Exception {
		Map<String, String> body = new HashMap<>(Map.of("email", email, "password", password));
		if (code != null) {
			body.put("code", code);
		}
		return mockMvc.perform(post("/api/v1/auth/login").contentType(MediaType.APPLICATION_JSON)
				.content(json.writeValueAsString(body)).with(request -> {
					request.setRemoteAddr(ip);
					return request;
				})).andReturn().getResponse().getStatus();
	}

	private int login(String code, String ip) throws Exception {
		return login(EMAIL, PASSWORD, code, ip);
	}

	private String code() {
		byte[] key = crypto.decrypt(jdbc.queryForObject("SELECT secret_encrypted FROM user_two_factor WHERE user_id = ?",
				String.class, admin.getId()), admin.getId());
		return Totp.code(key, Totp.step(clock.instant()));
	}

	private void runAfter(Duration time) {
		clock.advance(time);
		warnings.run();
	}

	private List<OutgoingEmail> sent() {
		return emails.sent();
	}

	private int unfinished() {
		return jdbc.queryForObject("SELECT count(*) FROM unfinished_sign_in", Integer.class);
	}

	@Test
	void anAbandonedSignInIsReportedOnceAfterTenMinutes() throws Exception {
		String at = java.time.format.DateTimeFormatter.ofPattern("d MMMM, HH:mm", java.util.Locale.ENGLISH)
				.format(clock.instant().atZone(java.time.ZoneId.of("Europe/Bucharest")));
		assertThat(login(null, HOME)).isEqualTo(403);

		runAfter(Duration.ofMinutes(10).minusSeconds(1));
		assertThat(sent()).isEmpty();
		runAfter(Duration.ofSeconds(1));
		runAfter(Duration.ofMinutes(1));

		assertThat(sent()).singleElement().satisfies(email -> {
			assertThat(email.to()).isEqualTo(EMAIL);
			assertThat(email.subject()).isEqualTo("Someone may know your Ana Fit Lab password");
			assertThat(email.body()).contains(at, HOME, "Forgot password").doesNotContain("{", PASSWORD);
		});
		assertThat(unfinished()).isZero();
	}

	@Test
	void theEmailIsInTheLanguageOfTheAccount() throws Exception {
		jdbc.update("UPDATE app_user SET locale = 'ro' WHERE id = ?", admin.getId());
		login(null, HOME);
		runAfter(Duration.ofMinutes(10));

		assertThat(sent()).singleElement().satisfies(email -> {
			assertThat(email.subject()).isEqualTo("Cineva ar putea să-ți știe parola Ana Fit Lab");
			assertThat(email.body()).contains(HOME, "Ai uitat parola?").doesNotContain("{");
		});
	}

	@Test
	void aSignInCompletedInTimeIsNotReported() throws Exception {
		login(null, HOME);
		clock.advance(Duration.ofMinutes(9));
		assertThat(login(code(), HOME)).isEqualTo(200);

		assertThat(unfinished()).isZero();
		runAfter(Duration.ofMinutes(10));
		assertThat(sent()).isEmpty();
	}

	@Test
	void tryingAgainDoesNotPostponeTheWarning() throws Exception {
		login(null, HOME);
		clock.advance(Duration.ofMinutes(9));
		login(null, HOME);
		runAfter(Duration.ofMinutes(1));

		assertThat(sent()).hasSize(1);
	}

	@Test
	void wrongCodesAreReportedToo() throws Exception {
		assertThat(login("not-a-code", HOME)).isEqualTo(400);
		runAfter(Duration.ofMinutes(10));

		assertThat(sent()).hasSize(1);
	}

	@Test
	void beingOverTheCodeLimitIsReportedToo() throws Exception {
		for (int i = 0; i < 5; i++) {
			login("not-a-code", ELSEWHERE);
		}
		assertThat(login("not-a-code", HOME)).isEqualTo(429);

		assertThat(jdbc.queryForList("SELECT ip FROM unfinished_sign_in", String.class))
				.containsExactlyInAnyOrder(HOME, ELSEWHERE);
	}

	@Test
	void signingInFromOneAddressDoesNotHideAnother() throws Exception {
		login(null, ELSEWHERE);
		login(null, HOME);
		clock.advance(Duration.ofMinutes(1));
		assertThat(login(code(), HOME)).isEqualTo(200);
		runAfter(Duration.ofMinutes(10));

		assertThat(sent()).singleElement().satisfies(email -> assertThat(email.body()).contains(ELSEWHERE));
	}

	@Test
	void atMostOneWarningADay() throws Exception {
		login(null, HOME);
		login(null, ELSEWHERE);
		runAfter(Duration.ofMinutes(10));
		assertThat(sent()).hasSize(1);
		assertThat(unfinished()).isZero();

		clock.advance(Duration.ofHours(23));
		login(null, HOME);
		runAfter(Duration.ofMinutes(10));
		assertThat(sent()).hasSize(1);

		clock.advance(Duration.ofHours(1));
		login(null, HOME);
		runAfter(Duration.ofMinutes(10));
		assertThat(sent()).hasSize(2);
	}

	@Test
	void resettingThePasswordCancelsTheWarning() throws Exception {
		login(null, ELSEWHERE);
		clock.advance(Duration.ofMinutes(1));
		accounts.confirmPasswordReset(actionTokens.issue(admin, ActionTokenPurpose.PASSWORD_RESET), NEW_PASSWORD, code());

		assertThat(unfinished()).isZero();
	}

	/** The limit was for the old password; the new one may leak the same day. */
	@Test
	void changingThePasswordCancelsTheWarningAndTheDailyLimit() throws Exception {
		login(null, ELSEWHERE);
		runAfter(Duration.ofMinutes(10));
		login(null, ELSEWHERE);
		accounts.changePassword(current, new ChangePasswordRequest(PASSWORD, NEW_PASSWORD, session));
		assertThat(unfinished()).isZero();

		login(EMAIL, NEW_PASSWORD, null, ELSEWHERE);
		runAfter(Duration.ofMinutes(10));
		assertThat(sent()).hasSize(2);
	}

	/** Two-factor login applies whatever the role; an ADMIN cannot change the email. */
	@Test
	void theWarningGoesToTheAddressTheAccountHasWhenItIsSent() throws Exception {
		jdbc.update("UPDATE app_user SET role = 'COACH' WHERE id = ?", admin.getId());
		assertThat(login(null, ELSEWHERE)).isEqualTo(403);
		emailChanges.confirm(actionTokens.issueEmailChange(admin, "new@x.test"));
		runAfter(Duration.ofMinutes(10));

		assertThat(sent()).singleElement().satisfies(email -> {
			assertThat(email.to()).isEqualTo("new@x.test");
			assertThat(email.subject()).isEqualTo("Someone may know your Ana Fit Lab password");
		});
	}

	@Test
	void aWrongPasswordOrAnAccountWithoutTwoFactorIsNotRecorded() throws Exception {
		fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach@x.test");
		assertThat(login("coach@x.test", PASSWORD, null, HOME)).isEqualTo(200);
		assertThat(login("coach@x.test", "wrong-password-1", null, HOME)).isEqualTo(401);
		assertThat(login(EMAIL, "wrong-password-1", null, HOME)).isEqualTo(401);

		assertThat(unfinished()).isZero();
	}

}
