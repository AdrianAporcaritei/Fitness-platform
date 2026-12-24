package com.anafitlab.backend.admin;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.util.UUID;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.junit.jupiter.params.provider.EnumSource;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.event.ApplicationEvents;
import org.springframework.test.context.event.RecordApplicationEvents;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.auth.service.AccountDeleted;
import com.anafitlab.backend.client.entity.CoachClient;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.support.AuditRows;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.RecordingEmailSender;
import com.anafitlab.backend.support.TestFixtures;

/** The deletion itself is covered by AccountDeletionTest and AccountDeletionWipeTest. */
@RecordApplicationEvents
class AdminDeleteClientTest extends IntegrationTestBase {

	private static final String EMAIL = "client@x.test";

	@Autowired
	MockMvc mockMvc;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	JdbcTemplate jdbc;

	@Autowired
	AuditRows audit;

	@Autowired
	RecordingEmailSender emails;

	@Autowired
	ApplicationEvents events;

	private AppUser admin;

	@BeforeEach
	void createAdmin() {
		admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "admin@x.test");
	}

	private AppUser client(UserStatus status) {
		return fixtures.user(Role.CLIENT, status, EMAIL, "Maria", "Pop");
	}

	private ResultActions delete(AppUser actor, UUID id, String password) throws Exception {
		var request = MockMvcRequestBuilders.delete("/api/v1/admin/users/{id}", id)
			.contentType(MediaType.APPLICATION_JSON)
			.content("{\"password\":\"" + password + "\"}");
		if (actor != null) {
			request.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor));
		}
		return mockMvc.perform(request);
	}

	private boolean exists(AppUser user) {
		return jdbc.queryForObject("SELECT count(*) FROM app_user WHERE id = ?", Integer.class, user.getId()) == 1;
	}

	private void assertUntouched(AppUser user) {
		assertThat(exists(user)).isTrue();
		assertThat(emails.lastTo(user.getEmail())).isNull();
		assertThat(audit.all()).isEmpty();
		assertThat(events.stream(AccountDeleted.class)).isEmpty();
	}

	@ParameterizedTest
	@EnumSource(UserStatus.class)
	void deletesAClientInAnyStatus(UserStatus accountStatus) throws Exception {
		AppUser coach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach@x.test");
		AppUser client = client(accountStatus);
		CoachClient link = fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String clientToken = fixtures.bearer(client);

		delete(admin, client.getId(), TestFixtures.PASSWORD).andExpect(status().isNoContent());

		assertThat(exists(client)).isFalse();
		assertThat(exists(coach)).isTrue();
		assertThat(events.stream(AccountDeleted.class))
			.containsExactly(new AccountDeleted(client.getId(), coach.getId(), link.getId()));
		mockMvc.perform(get("/api/v1/me").header(HttpHeaders.AUTHORIZATION, clientToken))
			.andExpect(status().isUnauthorized());
		mockMvc.perform(get("/api/v1/admin/users/{id}", client.getId())
				.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(admin)))
			.andExpect(status().isNotFound());
	}

	@ParameterizedTest
	@CsvSource({ "en, permanently deleted by the platform administrator",
			"ro, șterse definitiv de administratorul platformei" })
	void theEmailSaysTheAdministratorDidIt(String locale, String text) throws Exception {
		AppUser client = client(UserStatus.ACTIVE);
		fixtures.setLocale(client, locale);

		delete(admin, client.getId(), TestFixtures.PASSWORD).andExpect(status().isNoContent());

		assertThat(emails.lastTo(EMAIL).body()).contains("Maria").contains(text);
	}

	@Test
	void theAuditTrailNamesTheAdminButNotTheClient() throws Exception {
		AppUser client = client(UserStatus.ACTIVE);
		mockMvc.perform(put("/api/v1/admin/users/{id}/suspension", client.getId())
			.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(admin))).andExpect(status().isOk());

		delete(admin, client.getId(), TestFixtures.PASSWORD).andExpect(status().isNoContent());

		assertThat(audit.all()).extracting(AuditRows.AuditRow::action).containsExactlyInAnyOrder("UPDATE", "DELETE");
		assertThat(audit.all()).allSatisfy(row -> {
			assertThat(row.actorUserId()).isEqualTo(admin.getId());
			assertThat(row.entityType()).isEqualTo("app_user");
			assertThat(row.entityId()).isNull();
			assertThat(row.subjectUserId()).isNull();
		});
	}

	@Test
	void wrongPasswordsDeleteNothingAndAreLimited() throws Exception {
		AppUser client = client(UserStatus.ACTIVE);
		for (int i = 0; i < 5; i++) {
			delete(admin, client.getId(), "wrong-password-1").andExpect(status().isBadRequest())
				.andExpect(jsonPath("$.code").value("INVALID_CURRENT_PASSWORD"));
		}
		delete(admin, client.getId(), TestFixtures.PASSWORD).andExpect(status().isTooManyRequests());

		assertUntouched(client);
	}

	@Test
	void blankPasswordIsRequired() throws Exception {
		AppUser client = client(UserStatus.ACTIVE);

		delete(admin, client.getId(), " ").andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[0].code").value("REQUIRED"));

		assertUntouched(client);
	}

	@Test
	void coachesCannotBeDeleted() throws Exception {
		AppUser coach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach@x.test");

		delete(admin, coach.getId(), TestFixtures.PASSWORD).andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("ACCOUNT_DELETION_NOT_ALLOWED"));

		assertUntouched(coach);
	}

	@Test
	void adminsAndUnknownIdsAreNotFound() throws Exception {
		for (UUID id : new UUID[] { admin.getId(), UUID.randomUUID() }) {
			delete(admin, id, TestFixtures.PASSWORD).andExpect(status().isNotFound())
				.andExpect(jsonPath("$.code").value("USER_NOT_FOUND"));
		}
		assertUntouched(admin);
	}

	@Test
	void onlyAnAdminMayDelete() throws Exception {
		AppUser client = client(UserStatus.ACTIVE);
		AppUser coach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);

		delete(null, client.getId(), TestFixtures.PASSWORD).andExpect(status().isUnauthorized());
		delete(coach, client.getId(), TestFixtures.PASSWORD).andExpect(status().isForbidden());
		delete(client, client.getId(), TestFixtures.PASSWORD).andExpect(status().isForbidden());

		assertUntouched(client);
	}

}
