package com.anafitlab.backend.auth;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.sql.Timestamp;
import java.time.Duration;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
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
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.common.mail.OutgoingEmail;
import com.anafitlab.backend.support.AuditRows;
import com.anafitlab.backend.support.AuditRows.AuditRow;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.MutableClock;
import com.anafitlab.backend.support.RecordingEmailSender;
import com.anafitlab.backend.support.RowLockRace;
import com.anafitlab.backend.support.TestFixtures;

import tools.jackson.databind.json.JsonMapper;

/** Changing the email, confirmed from the new address (decision #65). */
class EmailChangeTest extends IntegrationTestBase {

	private static final String OLD = "old@x.test";
	private static final String NEW = "new@x.test";
	private static final String NEW_PASSWORD = "brand-new-pass-9";
	private static final String LOCK_USER = "SELECT 1 FROM app_user WHERE id = ? FOR UPDATE";

	@Autowired
	MockMvc mockMvc;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	MutableClock clock;

	@Autowired
	JdbcTemplate jdbc;

	@Autowired
	DataSource dataSource;

	@Autowired
	JsonMapper json;

	@Autowired
	RecordingEmailSender emails;

	@Autowired
	AuditRows auditRows;

	private AppUser user;

	@BeforeEach
	void createUser() {
		user = fixtures.user(Role.COACH, UserStatus.ACTIVE, OLD);
	}

	@FunctionalInterface
	private interface Request {

		ResultActions send() throws Exception;

	}

	private ResultActions send(MockHttpServletRequestBuilder request, AppUser as, Map<String, String> body)
			throws Exception {
		if (as != null) {
			request.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(as));
		}
		if (body != null) {
			request.contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsString(body));
		}
		return mockMvc.perform(request);
	}

	private ResultActions request(AppUser as, String newEmail, String password) throws Exception {
		Map<String, String> body = new HashMap<>();
		body.put("newEmail", newEmail);
		body.put("currentPassword", password);
		return send(post("/api/v1/me/email-change"), as, body);
	}

	private ResultActions request(String newEmail) throws Exception {
		return request(user, newEmail, TestFixtures.PASSWORD);
	}

	private ResultActions resend(AppUser as) throws Exception {
		return send(post("/api/v1/me/email-change/resend"), as, null);
	}

	private ResultActions cancel(AppUser as) throws Exception {
		return send(delete("/api/v1/me/email-change"), as, null);
	}

	private ResultActions confirm(String token) throws Exception {
		return send(post("/api/v1/auth/confirm-email-change"), null, Map.of("token", token));
	}

	private ResultActions login(String email) throws Exception {
		return login(email, TestFixtures.PASSWORD);
	}

	private ResultActions login(String email, String password) throws Exception {
		return send(post("/api/v1/auth/login"), null, Map.of("email", email, "password", password));
	}

	private ResultActions requestReset(String email) throws Exception {
		return send(post("/api/v1/auth/password-reset/request"), null, Map.of("email", email));
	}

	private ResultActions reset(String token) throws Exception {
		return send(post("/api/v1/auth/password-reset/confirm"), null,
				Map.of("token", token, "newPassword", NEW_PASSWORD));
	}

	private ResultActions changePassword() throws Exception {
		return send(post("/api/v1/me/password"), user, Map.of("currentPassword", TestFixtures.PASSWORD, "newPassword",
				NEW_PASSWORD, "refreshToken", "none"));
	}

	private ResultActions me() throws Exception {
		return send(get("/api/v1/me"), user, null).andExpect(status().isOk());
	}

	private String tokenSentTo(String email) {
		return emails.extractToken(emails.lastTo(email));
	}

	/** Requests the change to {@link #NEW} and returns the token of its link. */
	private String requested() throws Exception {
		request(NEW).andExpect(status().isNoContent());
		return tokenSentTo(NEW);
	}

	private String currentEmail() {
		return jdbc.queryForObject("SELECT email FROM app_user WHERE id = ?", String.class, user.getId());
	}

	private int usableLinks() {
		return jdbc.queryForObject("""
				SELECT count(*) FROM user_action_token
				WHERE user_id = ? AND purpose = 'EMAIL_CHANGE' AND used_at IS NULL""", Integer.class, user.getId());
	}

	private static void refused(ResultActions result, int status, String code) throws Exception {
		result.andExpect(status().is(status)).andExpect(jsonPath("$.code").value(code));
	}

	private static Runnable storing(AtomicInteger status, Request request) {
		return () -> {
			try {
				status.set(request.send().andReturn().getResponse().getStatus());
			}
			catch (Exception e) {
				throw new IllegalStateException(e);
			}
		};
	}

	/** Sends both requests at once; {@code first} gets the user row first. @return their statuses */
	private List<Integer> race(Request first, Request second) throws Exception {
		AtomicInteger firstStatus = new AtomicInteger();
		AtomicInteger secondStatus = new AtomicInteger();
		assertThat(RowLockRace.runInOrder(dataSource, LOCK_USER, user.getId(), storing(firstStatus, first),
				storing(secondStatus, second))).containsOnlyNulls();
		return List.of(firstStatus.get(), secondStatus.get());
	}

	@Test
	void theOldEmailStaysUntilConfirmed() throws Exception {
		me().andExpect(jsonPath("$.pendingEmail").value(nullValue()));
		requested();
		me().andExpect(jsonPath("$.email").value(OLD)).andExpect(jsonPath("$.pendingEmail").value(NEW));
		String session = login(OLD).andExpect(status().isOk()).andExpect(jsonPath("$.user.pendingEmail").value(NEW))
				.andReturn().getResponse().getContentAsString();
		send(post("/api/v1/auth/refresh"), null,
				Map.of("refreshToken", json.readTree(session).get("refreshToken").asString()))
				.andExpect(status().isOk()).andExpect(jsonPath("$.user.pendingEmail").value(NEW));
		login(NEW).andExpect(status().isUnauthorized());
	}

	@Test
	void sendsTheLinkToTheNewAddressAndANoticeToTheOld() throws Exception {
		request(NEW).andExpect(status().isNoContent());
		assertThat(emails.sent()).extracting(OutgoingEmail::to).containsExactlyInAnyOrder(NEW, OLD);
		OutgoingEmail confirmation = emails.lastTo(NEW);
		assertThat(confirmation.subject()).isEqualTo("Confirm your new Ana Fit Lab email address");
		assertThat(confirmation.body()).startsWith("Hi Test,")
				.contains("http://app.test/confirm-email-change?token=").contains("valid for 1 hour");
		OutgoingEmail notice = emails.lastTo(OLD);
		assertThat(notice.subject()).isEqualTo("A new email was requested for your Ana Fit Lab account");
		assertThat(notice.body()).startsWith("Hi Test,").contains("reset your password")
				.contains("If no reset email arrives, the address was already changed")
				.contains("contact address in our privacy policy")
				.doesNotContain(NEW, "http", "token");
	}

	/** An address nobody confirmed may be a mistyped one that belongs to a stranger. */
	@Test
	void anUnconfirmedOldAddressGetsNoNotice() throws Exception {
		user = fixtures.user(Role.CLIENT, UserStatus.PENDING, "typo@x.test");
		request(NEW).andExpect(status().isNoContent());
		assertThat(emails.sent()).extracting(OutgoingEmail::to).containsExactly(NEW);
	}

	@Test
	void emailsAreInTheUsersLanguage() throws Exception {
		fixtures.setLocale(user, "ro");
		request(NEW).andExpect(status().isNoContent());
		assertThat(emails.lastTo(NEW).body()).startsWith("Salut, Test,")
				.contains("http://app.test/confirm-email-change?token=").contains("valabil 1 oră");
		assertThat(emails.lastTo(OLD).body()).startsWith("Salut, Test,").contains("resetează")
				.contains("Dacă nu primești emailul de resetare, adresa a fost deja schimbată")
				.contains("adresa de contact din politica noastră de confidențialitate")
				.doesNotContain(NEW, "http", "token");
	}

	@Test
	void confirmingSwitchesTheEmail() throws Exception {
		jdbc.update("UPDATE app_user SET email_verified_at = '2020-01-01T00:00:00Z' WHERE id = ?", user.getId());
		confirm(requested()).andExpect(status().isNoContent());
		login(NEW).andExpect(status().isOk());
		login(OLD).andExpect(status().isUnauthorized());
		me().andExpect(jsonPath("$.email").value(NEW)).andExpect(jsonPath("$.pendingEmail").value(nullValue()));
		assertThat(jdbc.queryForObject("SELECT email_verified_at FROM app_user WHERE id = ?", Timestamp.class,
				user.getId()).toInstant()).isEqualTo(clock.instant());
	}

	@Test
	void confirmingIgnoresAStaleAccessToken() throws Exception {
		mockMvc.perform(post("/api/v1/auth/confirm-email-change").header(HttpHeaders.AUTHORIZATION, "Bearer stale")
				.contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsString(Map.of("token", requested()))))
				.andExpect(status().isNoContent());
	}

	@Test
	void confirmingEndsEverySession() throws Exception {
		String session = login(OLD).andReturn().getResponse().getContentAsString();
		confirm(requested()).andExpect(status().isNoContent());
		send(post("/api/v1/auth/refresh"), null,
				Map.of("refreshToken", json.readTree(session).get("refreshToken").asString()))
				.andExpect(status().isUnauthorized());
	}

	@Test
	void confirmingActivatesAPendingUser() throws Exception {
		user = fixtures.user(Role.CLIENT, UserStatus.PENDING, "typo@x.test");
		confirm(requested()).andExpect(status().isNoContent());
		login(NEW).andExpect(status().isOk()).andExpect(jsonPath("$.user.status").value("ACTIVE"));
	}

	@Test
	void oldResetAndVerificationLinksStopWorking() throws Exception {
		user = fixtures.user(Role.COACH, UserStatus.PENDING, "typo@x.test");
		send(post("/api/v1/auth/verify-email/resend"), user, null).andExpect(status().isNoContent());
		String verification = tokenSentTo("typo@x.test");
		requestReset("typo@x.test").andExpect(status().isAccepted());
		String reset = tokenSentTo("typo@x.test");

		confirm(requested()).andExpect(status().isNoContent());

		refused(reset(reset), 400, "INVALID_TOKEN");
		refused(send(post("/api/v1/auth/verify-email"), null, Map.of("token", verification)), 400, "INVALID_TOKEN");
	}

	@Test
	void normalizesTheNewEmail() throws Exception {
		request("  New@X.Test ").andExpect(status().isNoContent());
		me().andExpect(jsonPath("$.pendingEmail").value(NEW));
		confirm(tokenSentTo(NEW)).andExpect(status().isNoContent());
		assertThat(currentEmail()).isEqualTo(NEW);
	}

	@Test
	void refusesTheCurrentEmail() throws Exception {
		refused(request(OLD), 400, "EMAIL_UNCHANGED");
		refused(request(" OLD@X.TEST "), 400, "EMAIL_UNCHANGED");
		assertThat(emails.sent()).isEmpty();
	}

	@Test
	void validates() throws Exception {
		request(" ").andExpect(status().isBadRequest())
				.andExpect(jsonPath("$.errors[?(@.field=='newEmail')].code").value(hasItem("REQUIRED")));
		request("not-an-email").andExpect(status().isBadRequest())
				.andExpect(jsonPath("$.errors[?(@.field=='newEmail')].code").value(hasItem("INVALID_EMAIL")));
		request("a".repeat(250) + "@x.test").andExpect(status().isBadRequest())
				.andExpect(jsonPath("$.errors[?(@.field=='newEmail')].code").value(hasItem("TOO_LONG")));
		request(user, NEW, null).andExpect(status().isBadRequest())
				.andExpect(jsonPath("$.errors[?(@.field=='currentPassword')].code").value(hasItem("REQUIRED")));
		confirm(" ").andExpect(status().isBadRequest())
				.andExpect(jsonPath("$.errors[?(@.field=='token')].code").value(hasItem("REQUIRED")));
		refused(confirm("unknown"), 400, "INVALID_TOKEN");
	}

	@Test
	void wrongPasswordChangesNothing() throws Exception {
		for (int i = 0; i < 5; i++) {
			refused(request(user, NEW, "wrong-password-1"), 400, "INVALID_CURRENT_PASSWORD");
		}
		request(user, NEW, "wrong-password-1").andExpect(status().isTooManyRequests())
				.andExpect(header().exists("Retry-After"));
		assertThat(emails.sent()).isEmpty();
		assertThat(usableLinks()).isZero();
	}

	@Test
	void refusesAnAddressInUse() throws Exception {
		fixtures.user(Role.CLIENT, UserStatus.ACTIVE, NEW);
		refused(request("NEW@x.test"), 409, "EMAIL_TAKEN");
		assertThat(emails.sent()).isEmpty();
		assertThat(usableLinks()).isZero();
	}

	@Test
	void refusesAnAddressTakenMeanwhile() throws Exception {
		String session = login(OLD).andReturn().getResponse().getContentAsString();
		String token = requested();
		AppUser other = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, NEW);
		refused(confirm(token), 409, "EMAIL_TAKEN");
		me().andExpect(jsonPath("$.email").value(OLD)).andExpect(jsonPath("$.pendingEmail").value(NEW));
		send(post("/api/v1/auth/refresh"), null,
				Map.of("refreshToken", json.readTree(session).get("refreshToken").asString()))
				.andExpect(status().isOk());
		assertThat(auditRows.all()).noneMatch(r -> r.action().equals("UPDATE"));
		// the link was not used up: it works once the address is free again
		fixtures.delete(other);
		confirm(token).andExpect(status().isNoContent());
	}

	@Test
	void aNewRequestReplacesTheOldLink() throws Exception {
		String old = requested();
		request("newer@x.test").andExpect(status().isNoContent());
		refused(confirm(old), 400, "INVALID_TOKEN");
		me().andExpect(jsonPath("$.pendingEmail").value("newer@x.test"));
		confirm(tokenSentTo("newer@x.test")).andExpect(status().isNoContent());
		assertThat(currentEmail()).isEqualTo("newer@x.test");
	}

	@Test
	void twoRequestsAtOnceLeaveOneUsableLink() throws Exception {
		assertThat(race(() -> request("first@x.test"), () -> request("second@x.test"))).containsExactly(204, 204);
		assertThat(usableLinks()).isOne();
		refused(confirm(tokenSentTo("first@x.test")), 400, "INVALID_TOKEN");
		confirm(tokenSentTo("second@x.test")).andExpect(status().isNoContent());
	}

	@Test
	void resendReplacesTheLinkAndSendsNoNotice() throws Exception {
		refused(resend(user), 409, "NO_PENDING_EMAIL_CHANGE");
		String old = requested();
		emails.clear();
		resend(user).andExpect(status().isNoContent());
		assertThat(emails.sent()).extracting(OutgoingEmail::to).containsExactly(NEW);
		refused(confirm(old), 400, "INVALID_TOKEN");
		confirm(tokenSentTo(NEW)).andExpect(status().isNoContent());
		refused(resend(user), 409, "NO_PENDING_EMAIL_CHANGE");
	}

	@Test
	void cancelStopsTheLink() throws Exception {
		cancel(user).andExpect(status().isNoContent());
		String token = requested();
		cancel(user).andExpect(status().isNoContent());
		me().andExpect(jsonPath("$.pendingEmail").value(nullValue()));
		refused(confirm(token), 400, "INVALID_TOKEN");
		refused(resend(user), 409, "NO_PENDING_EMAIL_CHANGE");
	}

	@Test
	void theLinkExpiresAfterOneHourAndWorksOnce() throws Exception {
		String expired = requested();
		clock.advance(Duration.ofHours(1).plusSeconds(1));
		refused(confirm(expired), 400, "INVALID_TOKEN");
		me().andExpect(jsonPath("$.pendingEmail").value(nullValue()));
		refused(resend(user), 409, "NO_PENDING_EMAIL_CHANGE");
		String token = requested();
		confirm(token).andExpect(status().isNoContent());
		refused(confirm(token), 400, "INVALID_TOKEN");
	}

	@Test
	void limitsEmailsPerAccount() throws Exception {
		requested();
		resend(user).andExpect(status().isNoContent());
		resend(user).andExpect(status().isNoContent());
		String token = tokenSentTo(NEW);
		resend(user).andExpect(status().isTooManyRequests()).andExpect(header().exists("Retry-After"));
		request("newer@x.test").andExpect(status().isTooManyRequests());
		// counted before the address lookup, so the limit also bounds probing for registered addresses
		fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "taken@x.test");
		request("taken@x.test").andExpect(status().isTooManyRequests());
		AppUser other = fixtures.user(Role.COACH, UserStatus.ACTIVE, "other@x.test");
		request(other, "newer@x.test", TestFixtures.PASSWORD).andExpect(status().isNoContent());
		// the refused ones did not touch the last link
		confirm(token).andExpect(status().isNoContent());
	}

	@Test
	void suspendedAccountCannotConfirm() throws Exception {
		String token = requested();
		jdbc.update("UPDATE app_user SET status = 'SUSPENDED' WHERE id = ?", user.getId());
		refused(confirm(token), 403, "ACCOUNT_SUSPENDED");
		assertThat(currentEmail()).isEqualTo(OLD);
		assertThat(usableLinks()).isOne();
	}

	/** The change was requested before the account was converted to ADMIN, whose email cannot change this way. */
	@Test
	void anAccountThatIsNowAdminCannotConfirm() throws Exception {
		String token = requested();
		jdbc.update("UPDATE app_user SET role = 'ADMIN' WHERE id = ?", user.getId());
		refused(confirm(token), 400, "INVALID_TOKEN");
		assertThat(currentEmail()).isEqualTo(OLD);
		assertThat(usableLinks()).isOne();
		assertThat(auditRows.all()).isEmpty();
	}

	@Test
	void adminIsRefused() throws Exception {
		AppUser admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "admin@x.test");
		refused(request(admin, NEW, TestFixtures.PASSWORD), 403, "FORBIDDEN");
		refused(resend(admin), 403, "FORBIDDEN");
		refused(cancel(admin), 403, "FORBIDDEN");
	}

	@Test
	void requiresSignIn() throws Exception {
		request(null, NEW, TestFixtures.PASSWORD).andExpect(status().isUnauthorized());
		resend(null).andExpect(status().isUnauthorized());
		cancel(null).andExpect(status().isUnauthorized());
	}

	@Test
	void auditsWithoutAddresses() throws Exception {
		String token = requested();
		assertThat(auditRows.all()).isEmpty();
		confirm(token).andExpect(status().isNoContent());
		assertThat(auditRows.all()).singleElement().satisfies(row -> {
			assertThat(row).extracting(AuditRow::action, AuditRow::entityType, AuditRow::entityId,
					AuditRow::actorUserId, AuditRow::subjectUserId)
					.containsExactly("UPDATE", "app_user", user.getId(), user.getId(), user.getId());
			assertThat(row.details()).isEqualTo(Map.of("fields", List.of("email")));
		});
		assertThat(jdbc.queryForObject("SELECT a::text FROM audit_log a", String.class)).doesNotContain("x.test");
	}

	/** The profile edit read the user, old email included, before the confirmation committed; it saves after. */
	@Test
	void aProfileEditDuringTheConfirmationKeepsTheNewEmail() throws Exception {
		String token = requested();
		assertThat(race(() -> confirm(token),
				() -> send(patch("/api/v1/me"), user, Map.of("firstName", "Maria")))).containsExactly(204, 200);
		me().andExpect(jsonPath("$.email").value(NEW)).andExpect(jsonPath("$.firstName").value("Maria"));
	}

	/** The request that got in first is cancelled by the password change that waited for it. */
	@Test
	void aPasswordChangeAfterARacingRequestCancelsIt() throws Exception {
		assertThat(race(() -> request(NEW), this::changePassword)).containsExactly(204, 204);
		refused(confirm(tokenSentTo(NEW)), 400, "INVALID_TOKEN");
	}

	/** The request waited for the password change, so the old password no longer opens it. */
	@Test
	void aRequestAfterARacingPasswordChangeNeedsTheNewPassword() throws Exception {
		assertThat(race(this::changePassword, () -> request(NEW))).containsExactly(204, 400);
		assertThat(usableLinks()).isZero();
		assertThat(emails.sent()).isEmpty();
	}

	/** Two changes with the old password: the second must not undo the first. */
	@Test
	void aPasswordChangeChecksThePasswordOfTheMoment() throws Exception {
		assertThat(race(this::changePassword, () -> send(post("/api/v1/me/password"), user,
				Map.of("currentPassword", TestFixtures.PASSWORD, "newPassword", "third-password-3", "refreshToken",
						"none")))).containsExactly(204, 400);
		login(OLD, NEW_PASSWORD).andExpect(status().isOk());
	}

	/** Otherwise the old mailbox would get a reset link that works after the change. */
	@Test
	void aResetRequestedDuringTheConfirmationSendsNothing() throws Exception {
		String token = requested();
		emails.clear();
		assertThat(race(() -> confirm(token), () -> requestReset(OLD))).containsExactly(204, 202);
		assertThat(emails.sent()).isEmpty();
	}

	@Test
	void aConfirmationAfterARacingResetRequestKillsItsLink() throws Exception {
		String token = requested();
		assertThat(race(() -> requestReset(OLD), () -> confirm(token))).containsExactly(202, 204);
		refused(reset(tokenSentTo(OLD)), 400, "INVALID_TOKEN");
	}

	/** Both need the user row and the token row; taking them in opposite orders would be a deadlock. */
	@Test
	void aResendAndAConfirmationAtOnceBothFinish() throws Exception {
		String token = requested();
		assertThat(race(() -> resend(user), () -> confirm(token))).containsExactly(204, 400);
		confirm(tokenSentTo(NEW)).andExpect(status().isNoContent());
	}

	/** The confirmation invalidates the reset link that the reset is using. */
	@Test
	void aConfirmationAndAResetAtOnceBothFinish() throws Exception {
		requestReset(OLD).andExpect(status().isAccepted());
		String reset = tokenSentTo(OLD);
		String token = requested();
		assertThat(race(() -> confirm(token), () -> reset(reset))).containsExactly(204, 400);
		assertThat(currentEmail()).isEqualTo(NEW);
	}

}
