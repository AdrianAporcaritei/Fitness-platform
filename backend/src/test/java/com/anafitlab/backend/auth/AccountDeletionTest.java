package com.anafitlab.backend.auth;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Duration;
import java.util.List;
import java.util.Locale;
import java.util.UUID;
import java.util.concurrent.CopyOnWriteArrayList;

import javax.sql.DataSource;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.MessageSource;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.event.ApplicationEvents;
import org.springframework.test.context.event.RecordApplicationEvents;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.auth.service.AccountDeleted;
import com.anafitlab.backend.client.entity.CoachClient;
import com.anafitlab.backend.client.entity.CoachInvite;
import com.anafitlab.backend.client.entity.InviteStatus;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.common.mail.OutgoingEmail;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.RecordingEmailSender;
import com.anafitlab.backend.support.RowLockRace;
import com.anafitlab.backend.support.TestFixtures;
import com.anafitlab.backend.support.TestSupportConfig;
import com.jayway.jsonpath.JsonPath;

@RecordApplicationEvents
class AccountDeletionTest extends IntegrationTestBase {

	@Autowired
	MockMvc mockMvc;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	RecordingEmailSender emails;

	@Autowired
	JdbcTemplate jdbc;

	@Autowired
	MessageSource messages;

	@Autowired
	ApplicationEvents events;

	@Autowired
	DataSource dataSource;

	private ResultActions deleteMe(AppUser user, String password) throws Exception {
		return mockMvc.perform(delete("/api/v1/me").header(HttpHeaders.AUTHORIZATION, fixtures.bearer(user))
				.contentType(MediaType.APPLICATION_JSON).content("{\"password\":\"" + password + "\"}"));
	}

	private AppUser client(String email) {
		return fixtures.user(Role.CLIENT, UserStatus.ACTIVE, email, "Maria", "Pop");
	}

	private int count(String sql, Object... args) {
		return jdbc.queryForObject(sql, Integer.class, args);
	}

	private boolean exists(AppUser user) {
		return count("SELECT count(*) FROM app_user WHERE id = ?", user.getId()) == 1;
	}

	@Test
	void deletesClientAndSendsEmail() throws Exception {
		AppUser coach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach@x.test");
		AppUser client = client("c@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);

		deleteMe(client, TestFixtures.PASSWORD).andExpect(status().isNoContent());

		assertThat(exists(client)).isFalse();
		assertThat(exists(coach)).isTrue();
		assertThat(count("SELECT count(*) FROM coach_client WHERE client_id = ?", client.getId())).isZero();
		OutgoingEmail email = emails.lastTo("c@x.test");
		assertThat(email.subject()).isEqualTo(messages.getMessage("email.deleted.subject", null, Locale.ENGLISH));
		assertThat(email.body()).contains("Maria");
	}

	@Test
	void publishesTheCurrentRelationship() throws Exception {
		AppUser coach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach@x.test");
		AppUser linked = client("c@x.test");
		CoachClient link = fixtures.link(coach, linked, RelationshipStatus.PAUSED);
		AppUser ended = client("d@x.test");
		fixtures.link(coach, ended, RelationshipStatus.ENDED);

		deleteMe(linked, TestFixtures.PASSWORD).andExpect(status().isNoContent());
		deleteMe(ended, TestFixtures.PASSWORD).andExpect(status().isNoContent());

		assertThat(events.stream(AccountDeleted.class)).containsExactly(
				new AccountDeleted(linked.getId(), coach.getId(), link.getId()),
				new AccountDeleted(ended.getId(), null, null));
	}

	@Test
	void emailFollowsTheUsersLocale() throws Exception {
		AppUser client = client("c@x.test");
		fixtures.setLocale(client, "ro");

		deleteMe(client, TestFixtures.PASSWORD).andExpect(status().isNoContent());

		OutgoingEmail email = emails.lastTo("c@x.test");
		assertThat(email.subject()).isEqualTo("Contul tău Ana Fit Lab a fost șters");
		assertThat(email.body()).startsWith("Salut, Maria,");
	}

	@Test
	void wrongPasswordDeletesNothing() throws Exception {
		AppUser client = client("c@x.test");

		deleteMe(client, "wrong-password-1").andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("INVALID_CURRENT_PASSWORD"));

		assertThat(exists(client)).isTrue();
		assertThat(emails.lastTo("c@x.test")).isNull();
	}

	@Test
	void sixthWrongPasswordIs429() throws Exception {
		AppUser client = client("c@x.test");
		for (int i = 0; i < 5; i++) {
			deleteMe(client, "wrong-password-1").andExpect(status().isBadRequest());
		}

		deleteMe(client, "wrong-password-1").andExpect(status().isTooManyRequests());

		assertThat(exists(client)).isTrue();
	}

	@Test
	void blankPasswordIsRequired() throws Exception {
		AppUser client = client("c@x.test");

		deleteMe(client, " ").andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[0].field").value("password"))
			.andExpect(jsonPath("$.errors[0].code").value("REQUIRED"));

		assertThat(exists(client)).isTrue();
	}

	@Test
	void coachAndAdminAreForbidden() throws Exception {
		for (Role role : new Role[] {Role.COACH, Role.ADMIN}) {
			AppUser user = fixtures.user(role, UserStatus.ACTIVE, role.name().toLowerCase() + "@x.test");

			deleteMe(user, TestFixtures.PASSWORD).andExpect(status().isForbidden())
				.andExpect(jsonPath("$.code").value("ACCOUNT_DELETION_NOT_ALLOWED"));

			assertThat(exists(user)).isTrue();
		}
	}

	@Test
	void noTokenIs401() throws Exception {
		mockMvc.perform(delete("/api/v1/me").contentType(MediaType.APPLICATION_JSON)
				.content("{\"password\":\"x\"}")).andExpect(status().isUnauthorized());
	}

	@Test
	void usedInviteDeletedOtherInvitesKept() throws Exception {
		AppUser coach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach@x.test");
		AppUser client = client("c@x.test");
		CoachInvite used = fixtures.invite(coach, "Maria Pop", "c@x.test", InviteStatus.USED,
				TestSupportConfig.START.plus(Duration.ofDays(7)));
		jdbc.update("UPDATE coach_invite SET used_by_client_id = ? WHERE id = ?", client.getId(), used.getId());
		CoachInvite pending = fixtures.invite(coach, "Maria Pop", "c@x.test", InviteStatus.PENDING,
				TestSupportConfig.START.plus(Duration.ofDays(7)));

		deleteMe(client, TestFixtures.PASSWORD).andExpect(status().isNoContent());

		assertThat(jdbc.queryForList("SELECT id FROM coach_invite", UUID.class)).containsExactly(pending.getId());
	}

	@Test
	void deletingClientRemovesNotificationsOnBothSides() throws Exception {
		AppUser coach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach@x.test");
		AppUser client = client("c@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		AppUser otherCoach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "other@x.test");
		AppUser otherClient = client("d@x.test");
		notification(client, coach);
		notification(coach, client);
		notification(otherCoach, otherClient);

		deleteMe(client, TestFixtures.PASSWORD).andExpect(status().isNoContent());

		assertThat(count("SELECT count(*) FROM notification WHERE user_id = ? OR related_user_id = ?", client.getId(),
				client.getId())).isZero();
		assertThat(jdbc.queryForList("SELECT user_id FROM notification", UUID.class))
			.containsExactly(otherCoach.getId());
	}

	@Test
	void auditRowsAnonymised() throws Exception {
		AppUser coach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach@x.test");
		AppUser client = client("c@x.test");
		UUID asActor = audit(client.getId(), coach.getId());
		UUID asSubject = audit(coach.getId(), client.getId());
		UUID unrelated = audit(coach.getId(), coach.getId());

		jdbc.update("UPDATE audit_log SET entity_id = ? WHERE id = ?", client.getId(), asSubject);
		jdbc.update("UPDATE audit_log SET entity_id = ? WHERE id = ?", coach.getId(), unrelated);

		deleteMe(client, TestFixtures.PASSWORD).andExpect(status().isNoContent());

		assertThat(entityId(asSubject)).isNull();
		assertThat(entityId(unrelated)).isEqualTo(coach.getId());
		assertThat(auditRow(asActor)).isEqualTo("null|" + coach.getId() + "|null");
		assertThat(auditRow(asSubject)).isEqualTo(coach.getId() + "|null|null");
		assertThat(auditRow(unrelated)).isEqualTo(coach.getId() + "|" + coach.getId() + "|10.0.0.1");
	}

	@Test
	void staleAccessTokenIs401() throws Exception {
		AppUser client = client("c@x.test");
		String bearer = fixtures.bearer(client);
		deleteMe(client, TestFixtures.PASSWORD).andExpect(status().isNoContent());

		mockMvc.perform(get("/api/v1/me").header(HttpHeaders.AUTHORIZATION, bearer))
			.andExpect(status().isUnauthorized());
		mockMvc.perform(patch("/api/v1/me").header(HttpHeaders.AUTHORIZATION, bearer)
				.contentType(MediaType.APPLICATION_JSON).content("{\"firstName\":\"Ana\"}"))
			.andExpect(status().isUnauthorized());
		// A list read would answer 200 and empty if the token were still accepted.
		mockMvc.perform(get("/api/v1/conversations").header(HttpHeaders.AUTHORIZATION, bearer))
			.andExpect(status().isUnauthorized());
	}

	@Test
	void staleRefreshTokenFails() throws Exception {
		AppUser client = client("c@x.test");
		String body = mockMvc
			.perform(post("/api/v1/auth/login").contentType(MediaType.APPLICATION_JSON)
					.content("{\"email\":\"c@x.test\",\"password\":\"" + TestFixtures.PASSWORD + "\"}"))
			.andExpect(status().isOk())
			.andReturn().getResponse().getContentAsString();
		String refreshToken = JsonPath.read(body, "$.refreshToken");
		deleteMe(client, TestFixtures.PASSWORD).andExpect(status().isNoContent());

		mockMvc.perform(post("/api/v1/auth/refresh").contentType(MediaType.APPLICATION_JSON)
				.content("{\"refreshToken\":\"" + refreshToken + "\"}"))
			.andExpect(status().isUnauthorized())
			.andExpect(jsonPath("$.code").value("INVALID_REFRESH_TOKEN"));
	}

	@Test
	void concurrentDeletionsDeleteOnceAndSendOneEmail() throws Exception {
		AppUser client = client("c@x.test");
		List<Integer> statuses = new CopyOnWriteArrayList<>();
		Runnable deletion = () -> statuses.add(statusOfDelete(client));

		List<Throwable> outcomes = RowLockRace.runAll(dataSource, "SELECT id FROM app_user WHERE id = ? FOR UPDATE",
				client.getId(), deletion, deletion);

		assertThat(outcomes).containsOnlyNulls();
		assertThat(statuses).containsExactlyInAnyOrder(204, 401);
		assertThat(emails.sent()).filteredOn(email -> email.to().equals("c@x.test")).hasSize(1);
	}

	/**
	 * A login committing while the deletion runs holds the key-share lock of its audit row's foreign key. The
	 * deletion must wait for it before clearing the audit trail, or that row keeps the client's IP and id.
	 */
	@Test
	void auditRowCommittedDuringDeletionIsAnonymised() throws Exception {
		AppUser client = client("c@x.test");

		Throwable failure = RowLockRace.run(dataSource, "SELECT id FROM app_user WHERE id = ? FOR KEY SHARE", """
				INSERT INTO audit_log (id, actor_user_id, action, entity_type, entity_id, ip_address, occurred_at)
				SELECT gen_random_uuid(), id, 'UPDATE', 'app_user', id, '10.0.0.1', now()
				FROM app_user WHERE id = ?""", client.getId(), () -> statusOfDelete(client));

		assertThat(failure).isNull();
		assertThat(exists(client)).isFalse();
		assertThat(count("SELECT count(*) FROM audit_log WHERE ip_address IS NOT NULL OR entity_id = ?",
				client.getId())).isZero();
	}

	private int statusOfDelete(AppUser user) {
		try {
			return deleteMe(user, TestFixtures.PASSWORD).andReturn().getResponse().getStatus();
		}
		catch (Exception e) {
			throw new IllegalStateException(e);
		}
	}

	private void notification(AppUser recipient, AppUser related) {
		jdbc.update("""
				INSERT INTO notification (user_id, related_user_id, type, payload)
				VALUES (?, ?, 'RECIPE_CUSTOMIZED', '{}')""", recipient.getId(), related.getId());
	}

	private UUID audit(UUID actor, UUID subject) {
		UUID id = UUID.randomUUID();
		jdbc.update("""
				INSERT INTO audit_log (id, actor_user_id, action, entity_type, subject_user_id, ip_address, occurred_at)
				VALUES (?, ?, 'UPDATE', 'app_user', ?, '10.0.0.1', now())""", id, actor, subject);
		return id;
	}

	private UUID entityId(UUID auditId) {
		return jdbc.queryForObject("SELECT entity_id FROM audit_log WHERE id = ?", UUID.class, auditId);
	}

	/** actor|subject|ip */
	private String auditRow(UUID id) {
		return jdbc.queryForObject("""
				SELECT coalesce(actor_user_id::text, 'null') || '|' || coalesce(subject_user_id::text, 'null') || '|'
				       || coalesce(host(ip_address), 'null')
				FROM audit_log WHERE id = ?""", String.class, id);
	}

}
