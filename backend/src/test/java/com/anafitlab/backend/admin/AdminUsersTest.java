package com.anafitlab.backend.admin;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.TestFixtures;

import tools.jackson.databind.json.JsonMapper;

class AdminUsersTest extends IntegrationTestBase {

	private static final Instant BASE = Instant.parse("2026-01-01T10:00:00Z");

	@Autowired
	MockMvc mockMvc;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	JdbcTemplate jdbc;

	@Autowired
	JsonMapper json;

	private AppUser admin;

	private AppUser admin() {
		if (admin == null) {
			admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "admin@x.test");
		}
		return admin;
	}

	private AppUser coach(String email) {
		return fixtures.user(Role.COACH, UserStatus.ACTIVE, email);
	}

	private AppUser client(String email) {
		return fixtures.user(Role.CLIENT, UserStatus.ACTIVE, email);
	}

	private ResultActions call(AppUser actor, String path) throws Exception {
		var request = get("/api/v1/admin/users" + path);
		if (actor != null) {
			request.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor));
		}
		return mockMvc.perform(request);
	}

	private ResultActions list(String query) throws Exception {
		return call(admin(), "?" + query);
	}

	private ResultActions single(UUID id) throws Exception {
		return call(admin(), "/" + id);
	}

	private void createdAt(AppUser user, Instant instant) {
		jdbc.update("UPDATE app_user SET created_at = ? WHERE id = ?", Timestamp.from(instant), user.getId());
	}

	private void lastLogin(AppUser user, Instant instant) {
		jdbc.update("UPDATE app_user SET last_login_at = ? WHERE id = ?", Timestamp.from(instant), user.getId());
	}

	private void refreshToken(AppUser user, Instant createdAt) {
		jdbc.update(
				"INSERT INTO refresh_token (user_id, token_hash, family_id, expires_at, created_at) VALUES (?, ?, ?, ?, ?)",
				user.getId(), UUID.randomUUID().toString(), UUID.randomUUID(),
				Timestamp.from(createdAt.plusSeconds(3600)), Timestamp.from(createdAt));
	}

	@Test
	void needsAdmin() throws Exception {
		AppUser coach = coach("coach@x.test");
		AppUser client = client("client@x.test");
		for (String path : List.of("?role=COACH", "/" + coach.getId())) {
			call(null, path).andExpect(status().isUnauthorized());
			call(coach, path).andExpect(status().isForbidden());
			call(client, path).andExpect(status().isForbidden());
		}
	}

	@Test
	void roleIsRequiredAndAdminIsNotAccepted() throws Exception {
		call(admin(), "").andExpect(status().isBadRequest()).andExpect(jsonPath("$.code").value("MALFORMED_REQUEST"));
		list("role=ADMIN").andExpect(status().isBadRequest()).andExpect(jsonPath("$.code").value("MALFORMED_REQUEST"));
	}

	@Test
	void rejectsOutOfRangeParameters() throws Exception {
		list("role=COACH&q=" + "a".repeat(101)).andExpect(status().isBadRequest())
				.andExpect(jsonPath("$.errors[0].code").value("TOO_LONG"));
		list("role=COACH&page=-1").andExpect(status().isBadRequest())
				.andExpect(jsonPath("$.errors[0].code").value("MIN"));
		list("role=COACH&size=101").andExpect(status().isBadRequest())
				.andExpect(jsonPath("$.errors[0].code").value("MAX"));
	}

	@Test
	void newestSignupFirstAndPaged() throws Exception {
		AppUser old = coach("old@x.test");
		AppUser newest = coach("newest@x.test");
		AppUser middle = coach("middle@x.test");
		createdAt(old, BASE);
		createdAt(newest, BASE.plusSeconds(120));
		createdAt(middle, BASE.plusSeconds(60));
		client("client@x.test");

		list("role=COACH&size=2").andExpect(status().isOk())
				.andExpect(jsonPath("$.items.length()").value(2))
				.andExpect(jsonPath("$.items[0].email").value("newest@x.test"))
				.andExpect(jsonPath("$.items[1].email").value("middle@x.test"))
				.andExpect(jsonPath("$.page").value(0))
				.andExpect(jsonPath("$.size").value(2))
				.andExpect(jsonPath("$.totalItems").value(3))
				.andExpect(jsonPath("$.totalPages").value(2));
		list("role=COACH&size=2&page=1")
				.andExpect(jsonPath("$.items.length()").value(1))
				.andExpect(jsonPath("$.items[0].email").value("old@x.test"));
	}

	@Test
	void searchesNameAndEmailIgnoringCase() throws Exception {
		fixtures.user(Role.COACH, UserStatus.ACTIVE, "maria@x.test", "Maria", "Popescu");
		fixtures.user(Role.COACH, UserStatus.ACTIVE, "other@x.test", "Ion", "Ionescu");

		list("role=COACH&q=IA POP").andExpect(jsonPath("$.totalItems").value(1))
				.andExpect(jsonPath("$.items[0].email").value("maria@x.test"));
		list("role=COACH&q=OTHER@X").andExpect(jsonPath("$.totalItems").value(1))
				.andExpect(jsonPath("$.items[0].email").value("other@x.test"));
	}

	@Test
	void searchTreatsWildcardsLiterally() throws Exception {
		coach("a_b@x.test");
		coach("axb@x.test");

		list("role=COACH&q=a_b").andExpect(jsonPath("$.totalItems").value(1))
				.andExpect(jsonPath("$.items[0].email").value("a_b@x.test"));
		list("role=COACH&q=%25").andExpect(jsonPath("$.totalItems").value(0));
		call(admin(), "?role=COACH").andExpect(jsonPath("$.totalItems").value(2));
	}

	@Test
	void filtersByStatus() throws Exception {
		coach("active@x.test");
		fixtures.user(Role.COACH, UserStatus.SUSPENDED, "suspended@x.test");

		list("role=COACH&status=SUSPENDED").andExpect(jsonPath("$.totalItems").value(1))
				.andExpect(jsonPath("$.items[0].email").value("suspended@x.test"))
				.andExpect(jsonPath("$.items[0].status").value("SUSPENDED"));
	}

	@Test
	void clientCountIgnoresEnded() throws Exception {
		AppUser coach = coach("coach@x.test");
		fixtures.link(coach, client("a@x.test"), RelationshipStatus.ACTIVE);
		fixtures.link(coach, client("p@x.test"), RelationshipStatus.PAUSED);
		fixtures.link(coach, client("e@x.test"), RelationshipStatus.ENDED);

		single(coach.getId()).andExpect(jsonPath("$.clientCount").value(2))
				.andExpect(jsonPath("$.currentCoach").value((Object) null));
		single(coach("empty@x.test").getId()).andExpect(jsonPath("$.clientCount").value(0));
	}

	@Test
	void currentCoachForActiveAndPausedOnly() throws Exception {
		AppUser coach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach@x.test", "Ana", "Coach");
		AppUser active = client("a@x.test");
		AppUser paused = client("p@x.test");
		AppUser ended = client("e@x.test");
		AppUser none = client("n@x.test");
		fixtures.link(coach, active, RelationshipStatus.ACTIVE);
		fixtures.link(coach, paused, RelationshipStatus.PAUSED);
		fixtures.link(coach, ended, RelationshipStatus.ENDED);

		single(active.getId()).andExpect(jsonPath("$.currentCoach.id").value(coach.getId().toString()))
				.andExpect(jsonPath("$.currentCoach.firstName").value("Ana"))
				.andExpect(jsonPath("$.currentCoach.lastName").value("Coach"))
				.andExpect(jsonPath("$.currentCoach.relationshipStatus").value("ACTIVE"))
				.andExpect(jsonPath("$.clientCount").value((Object) null));
		single(paused.getId()).andExpect(jsonPath("$.currentCoach.relationshipStatus").value("PAUSED"));
		single(ended.getId()).andExpect(jsonPath("$.currentCoach").value((Object) null));
		single(none.getId()).andExpect(jsonPath("$.currentCoach").value((Object) null));
		list("role=CLIENT").andExpect(jsonPath("$.totalItems").value(4));
	}

	@Test
	void lastActiveIsTheLaterOfLoginAndSession() throws Exception {
		AppUser loginLater = coach("login@x.test");
		lastLogin(loginLater, BASE.plusSeconds(100));
		refreshToken(loginLater, BASE);
		AppUser sessionLater = coach("session@x.test");
		lastLogin(sessionLater, BASE);
		refreshToken(sessionLater, BASE.plusSeconds(50));
		refreshToken(sessionLater, BASE.plusSeconds(200));
		AppUser never = coach("never@x.test");

		single(loginLater.getId()).andExpect(jsonPath("$.lastActiveAt").value("2026-01-01T10:01:40Z"));
		single(sessionLater.getId()).andExpect(jsonPath("$.lastActiveAt").value("2026-01-01T10:03:20Z"));
		single(never.getId()).andExpect(jsonPath("$.lastActiveAt").value((Object) null));
	}

	@Test
	void adminIsNeverListedAndIs404() throws Exception {
		AppUser otherAdmin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "a2@x.test");

		for (String role : List.of("COACH", "CLIENT")) {
			list("role=" + role).andExpect(jsonPath("$.totalItems").value(0));
		}
		for (UUID id : List.of(otherAdmin.getId(), admin().getId(), UUID.randomUUID())) {
			single(id).andExpect(status().isNotFound())
					.andExpect(jsonPath("$.code").value("USER_NOT_FOUND"))
					.andExpect(jsonPath("$.detail").value("This account no longer exists."));
		}
	}

	private static List<String> keys(Map<?, ?> object) {
		return object.keySet().stream().map(String::valueOf).toList();
	}

	@Test
	void exposesOnlyTheAgreedFields() throws Exception {
		AppUser coach = coach("coach@x.test");
		String[] fields = { "id", "email", "firstName", "lastName", "role", "status", "locale", "createdAt",
				"emailVerifiedAt", "lastActiveAt", "clientCount", "currentCoach" };

		String one = single(coach.getId()).andExpect(status().isOk()).andReturn().getResponse().getContentAsString();
		assertThat(keys(json.readValue(one, Map.class))).containsExactlyInAnyOrder(fields);
		String page = list("role=COACH").andReturn().getResponse().getContentAsString();
		Map<?, ?> row = (Map<?, ?>) ((List<?>) json.readValue(page, Map.class).get("items")).get(0);
		assertThat(keys(row)).containsExactlyInAnyOrder(fields);
	}

}
