package com.anafitlab.backend.admin;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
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
import org.springframework.test.context.event.ApplicationEvents;
import org.springframework.test.context.event.RecordApplicationEvents;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.auth.service.AccountSuspended;
import com.anafitlab.backend.auth.service.RefreshTokenService;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.support.AuditRows;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.RecordingEmailSender;
import com.anafitlab.backend.support.RowLockRace;
import com.anafitlab.backend.support.TestFixtures;

import tools.jackson.databind.json.JsonMapper;

@RecordApplicationEvents
class AccountModerationTest extends IntegrationTestBase {

	private static final String EMAIL = "coach@x.test";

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
	RecordingEmailSender emails;

	@Autowired
	ApplicationEvents events;

	@Autowired
	RefreshTokenService refreshTokens;

	private AppUser admin() {
		return fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "admin@x.test");
	}

	private AppUser coach(UserStatus status) {
		return fixtures.user(Role.COACH, status, EMAIL);
	}

	private ResultActions as(AppUser actor, MockHttpServletRequestBuilder request) throws Exception {
		if (actor != null) {
			request.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor));
		}
		return mockMvc.perform(request);
	}

	private ResultActions suspend(AppUser actor, UUID id) throws Exception {
		return as(actor, put("/api/v1/admin/users/{id}/suspension", id));
	}

	private ResultActions reactivate(AppUser actor, UUID id) throws Exception {
		return as(actor, delete("/api/v1/admin/users/{id}/suspension", id));
	}

	private ResultActions resend(AppUser actor, UUID id) throws Exception {
		return as(actor, post("/api/v1/admin/users/{id}/verification-email", id));
	}

	private ResultActions anonymousPost(String path, Object body) throws Exception {
		return mockMvc.perform(post(path).contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsString(body)));
	}

	private ResultActions login(String email) throws Exception {
		return anonymousPost("/api/v1/auth/login", Map.of("email", email, "password", TestFixtures.PASSWORD));
	}

	private Map<?, ?> body(ResultActions result) throws Exception {
		return json.readValue(result.andReturn().getResponse().getContentAsString(), Map.class);
	}

	private String statusOf(AppUser user) {
		return jdbc.queryForObject("SELECT status FROM app_user WHERE id = ?", String.class, user.getId());
	}

	/** The entries written by the admin area, leaving out the logins some tests make. */
	private List<AuditRows.AuditRow> moderationAudit() {
		return audit.all().stream().filter(row -> row.action().equals("UPDATE")).toList();
	}

	private void assertAudited(AuditRows.AuditRow row, AppUser admin, AppUser user, Map<String, Object> details) {
		assertThat(row.entityType()).isEqualTo("app_user");
		assertThat(row.actorUserId()).isEqualTo(admin.getId());
		assertThat(row.entityId()).isEqualTo(user.getId());
		assertThat(row.subjectUserId()).isEqualTo(user.getId());
		assertThat(row.details()).isEqualTo(details);
	}

	private static Map<String, Object> statusChange(String status) {
		return Map.of("fields", List.of("status"), "status", status);
	}

	@Test
	void needsAdmin() throws Exception {
		AppUser target = coach(UserStatus.PENDING);
		AppUser otherCoach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "other@x.test");
		AppUser client = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "client@x.test");

		suspend(null, target.getId()).andExpect(status().isUnauthorized());
		reactivate(null, target.getId()).andExpect(status().isUnauthorized());
		resend(null, target.getId()).andExpect(status().isUnauthorized());
		for (AppUser actor : List.of(otherCoach, client)) {
			suspend(actor, target.getId()).andExpect(status().isForbidden());
			reactivate(actor, target.getId()).andExpect(status().isForbidden());
			resend(actor, target.getId()).andExpect(status().isForbidden());
		}

		assertThat(statusOf(target)).isEqualTo("PENDING");
		assertThat(emails.sent()).isEmpty();
		assertThat(audit.all()).isEmpty();
	}

	@Test
	void suspendEndsEverySession() throws Exception {
		AppUser user = coach(UserStatus.ACTIVE);
		Map<?, ?> session = body(login(EMAIL).andExpect(status().isOk()));
		var me = get("/api/v1/me").header(HttpHeaders.AUTHORIZATION, "Bearer " + session.get("accessToken"));
		mockMvc.perform(me).andExpect(status().isOk());

		suspend(admin(), user.getId()).andExpect(status().isOk())
				.andExpect(jsonPath("$.id").value(user.getId().toString()))
				.andExpect(jsonPath("$.status").value("SUSPENDED"));

		mockMvc.perform(me).andExpect(status().isUnauthorized());
		anonymousPost("/api/v1/auth/refresh", Map.of("refreshToken", session.get("refreshToken")))
				.andExpect(status().isForbidden()).andExpect(jsonPath("$.code").value("ACCOUNT_SUSPENDED"));
		login(EMAIL).andExpect(status().isForbidden()).andExpect(jsonPath("$.code").value("ACCOUNT_SUSPENDED"));
		assertThat(jdbc.queryForObject("SELECT count(*) FROM refresh_token WHERE user_id = ? AND revoked_at IS NULL",
				Integer.class, user.getId())).isZero();
	}

	@Test
	void suspendTwiceIsOneAuditEntry() throws Exception {
		AppUser admin = admin();
		AppUser user = coach(UserStatus.ACTIVE);

		suspend(admin, user.getId()).andExpect(status().isOk());
		suspend(admin, user.getId()).andExpect(status().isOk()).andExpect(jsonPath("$.status").value("SUSPENDED"));

		assertThat(moderationAudit()).singleElement().satisfies(row -> assertAudited(row, admin, user,
				statusChange("SUSPENDED")));
		assertThat(events.stream(AccountSuspended.class)).containsExactly(new AccountSuspended(user.getId()));
	}

	@Test
	void overlappingSuspensionsAreAuditedOnce() throws Exception {
		AppUser admin = admin();
		AppUser user = coach(UserStatus.ACTIVE);
		String bearer = fixtures.bearer(admin);
		Runnable suspension = () -> {
			try {
				mockMvc.perform(put("/api/v1/admin/users/{id}/suspension", user.getId())
						.header(HttpHeaders.AUTHORIZATION, bearer)).andExpect(status().isOk());
			}
			catch (Exception e) {
				throw new IllegalStateException(e);
			}
		};

		List<Throwable> outcomes = RowLockRace.runAll(dataSource, "SELECT 1 FROM app_user WHERE id = ? FOR UPDATE",
				user.getId(), suspension, suspension);

		assertThat(outcomes).containsOnlyNulls();
		assertThat(moderationAudit()).hasSize(1);
		assertThat(statusOf(user)).isEqualTo("SUSPENDED");
	}

	@Test
	void reactivateVerifiedBecomesActive() throws Exception {
		AppUser admin = admin();
		AppUser user = coach(UserStatus.SUSPENDED);

		reactivate(admin, user.getId()).andExpect(status().isOk()).andExpect(jsonPath("$.status").value("ACTIVE"));

		login(EMAIL).andExpect(status().isOk());
		assertThat(moderationAudit()).singleElement().satisfies(row -> assertAudited(row, admin, user,
				statusChange("ACTIVE")));
	}

	/** A login or refresh racing with the suspension can store its token after the suspension revoked them all. */
	@Test
	void reactivationRevivesNoOldSession() throws Exception {
		AppUser admin = admin();
		AppUser user = coach(UserStatus.ACTIVE);
		Object before = body(login(EMAIL).andExpect(status().isOk())).get("refreshToken");
		suspend(admin, user.getId()).andExpect(status().isOk());
		String during = refreshTokens.startFamily(user).raw();

		reactivate(admin, user.getId()).andExpect(status().isOk()).andExpect(jsonPath("$.status").value("ACTIVE"));

		for (Object token : List.of(before, during)) {
			anonymousPost("/api/v1/auth/refresh", Map.of("refreshToken", token)).andExpect(status().isUnauthorized())
					.andExpect(jsonPath("$.code").value("INVALID_REFRESH_TOKEN"));
		}
	}

	@Test
	void reactivateUnverifiedBecomesPending() throws Exception {
		AppUser admin = admin();
		AppUser user = coach(UserStatus.PENDING);
		suspend(admin, user.getId()).andExpect(status().isOk());

		reactivate(admin, user.getId()).andExpect(status().isOk()).andExpect(jsonPath("$.status").value("PENDING"));

		assertThat(statusOf(user)).isEqualTo("PENDING");
		assertThat(moderationAudit()).extracting(AuditRows.AuditRow::details)
				.containsExactlyInAnyOrder(statusChange("SUSPENDED"), statusChange("PENDING"));
	}

	@Test
	void reactivateAnActiveAccountChangesNothing() throws Exception {
		AppUser user = coach(UserStatus.ACTIVE);
		String session = refreshTokens.startFamily(user).raw();

		reactivate(admin(), user.getId()).andExpect(status().isOk()).andExpect(jsonPath("$.status").value("ACTIVE"));

		assertThat(audit.all()).isEmpty();
		anonymousPost("/api/v1/auth/refresh", Map.of("refreshToken", session)).andExpect(status().isOk());
	}

	@Test
	void suspendingACoachKeepsTheirClients() throws Exception {
		AppUser coach = coach(UserStatus.ACTIVE);
		AppUser client = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "client@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);

		suspend(admin(), coach.getId()).andExpect(status().isOk()).andExpect(jsonPath("$.clientCount").value(1));

		assertThat(jdbc.queryForObject("SELECT status FROM coach_client WHERE client_id = ?", String.class,
				client.getId())).isEqualTo("ACTIVE");
		as(client, get("/api/v1/me")).andExpect(status().isOk());
	}

	@Test
	void suspendedCoachInviteUnusableUntilReactivated() throws Exception {
		AppUser admin = admin();
		AppUser coach = coach(UserStatus.ACTIVE);
		Object code = body(as(coach, post("/api/v1/coach/clients").contentType(MediaType.APPLICATION_JSON)
				.content("{\"name\":\"Invitee\",\"email\":\"invitee@x.test\"}")).andExpect(status().isCreated()))
				.get("code");

		suspend(admin, coach.getId()).andExpect(status().isOk());
		mockMvc.perform(get("/api/v1/invites/{code}", code)).andExpect(status().isConflict())
				.andExpect(jsonPath("$.code").value("COACH_UNAVAILABLE"));

		reactivate(admin, coach.getId()).andExpect(status().isOk());
		mockMvc.perform(get("/api/v1/invites/{code}", code)).andExpect(status().isOk());
	}

	@Test
	void adminAndUnknownTargetsAre404() throws Exception {
		AppUser admin = admin();
		AppUser otherAdmin = fixtures.user(Role.ADMIN, UserStatus.PENDING, "admin2@x.test");

		for (UUID id : List.of(otherAdmin.getId(), UUID.randomUUID())) {
			suspend(admin, id).andExpect(status().isNotFound()).andExpect(jsonPath("$.code").value("USER_NOT_FOUND"));
			reactivate(admin, id).andExpect(status().isNotFound())
					.andExpect(jsonPath("$.code").value("USER_NOT_FOUND"));
			resend(admin, id).andExpect(status().isNotFound()).andExpect(jsonPath("$.code").value("USER_NOT_FOUND"));
		}

		assertThat(statusOf(otherAdmin)).isEqualTo("PENDING");
		assertThat(emails.sent()).isEmpty();
		assertThat(audit.all()).isEmpty();
	}

	@Test
	void resendSendsAWorkingLink() throws Exception {
		AppUser admin = admin();
		AppUser user = coach(UserStatus.PENDING);

		resend(admin, user.getId()).andExpect(status().isNoContent());

		assertThat(moderationAudit()).singleElement().satisfies(row -> assertAudited(row, admin, user,
				Map.of("reason", "VERIFICATION_RESENT")));
		anonymousPost("/api/v1/auth/verify-email", Map.of("token", emails.extractToken(emails.lastTo(EMAIL))))
				.andExpect(status().isNoContent());
		assertThat(statusOf(user)).isEqualTo("ACTIVE");
	}

	@Test
	void resendForVerifiedOrSuspendedIs409() throws Exception {
		AppUser admin = admin();
		AppUser active = coach(UserStatus.ACTIVE);
		AppUser suspended = fixtures.user(Role.COACH, UserStatus.SUSPENDED, "suspended@x.test");

		for (AppUser user : List.of(active, suspended)) {
			resend(admin, user.getId()).andExpect(status().isConflict())
					.andExpect(jsonPath("$.code").value("USER_NOT_PENDING"));
		}

		assertThat(emails.sent()).isEmpty();
		assertThat(audit.all()).isEmpty();
	}

	@Test
	void resendSharesTheUsersLimit() throws Exception {
		AppUser admin = admin();
		AppUser user = coach(UserStatus.PENDING);
		as(user, post("/api/v1/auth/verify-email/resend")).andExpect(status().isNoContent());
		resend(admin, user.getId()).andExpect(status().isNoContent());
		resend(admin, user.getId()).andExpect(status().isNoContent());

		resend(admin, user.getId()).andExpect(status().isTooManyRequests()).andExpect(header().exists("Retry-After"));

		assertThat(emails.sent()).hasSize(3);
		assertThat(moderationAudit()).hasSize(2);
	}

}
