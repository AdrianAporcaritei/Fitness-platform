package com.anafitlab.backend.profile;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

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

class ClientSummaryTest extends IntegrationTestBase {

	@Autowired
	MockMvc mockMvc;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	JdbcTemplate jdbc;

	private AppUser coach(String email) {
		return fixtures.user(Role.COACH, UserStatus.ACTIVE, email);
	}

	private AppUser client(String email) {
		return fixtures.user(Role.CLIENT, UserStatus.ACTIVE, email, "Ana", "Pop");
	}

	private ResultActions summary(AppUser actor, UUID clientId) throws Exception {
		return mockMvc.perform(get("/api/v1/clients/{id}", clientId).header(HttpHeaders.AUTHORIZATION,
				fixtures.bearer(actor)));
	}

	@Test
	void clientSeesOwnSummaryWithoutRelationship() throws Exception {
		AppUser client = client("cl@x.test");
		summary(client, client.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$.id").value(client.getId().toString()))
			.andExpect(jsonPath("$.firstName").value("Ana"))
			.andExpect(jsonPath("$.lastName").value("Pop"))
			.andExpect(jsonPath("$.email").value("cl@x.test"))
			.andExpect(jsonPath("$.relationshipStatus").value(org.hamcrest.Matchers.nullValue()))
			.andExpect(jsonPath("$.canWrite").value(true));
	}

	@Test
	void showsTheAvatar() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		summary(coach, client.getId()).andExpect(jsonPath("$.avatar").value(org.hamcrest.Matchers.nullValue()));
		jdbc.update("UPDATE app_user SET avatar = 'coach-bear' WHERE id = ?", client.getId());
		summary(coach, client.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$.avatar").value("coach-bear"));
	}

	@Test
	void activeCoachCanWrite() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		summary(coach, client.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$.relationshipStatus").value("ACTIVE"))
			.andExpect(jsonPath("$.canWrite").value(true));
	}

	@Test
	void pausedCoachReadsWithCanWriteFalse() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.PAUSED);
		summary(coach, client.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$.relationshipStatus").value("PAUSED"))
			.andExpect(jsonPath("$.canWrite").value(false));
	}

	@Test
	void endedCoachUnrelatedCoachAdminAndOtherClientGet404() throws Exception {
		AppUser endedCoach = coach("e@x.test");
		AppUser unrelated = coach("u@x.test");
		AppUser admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "a@x.test");
		AppUser other = client("o@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(endedCoach, client, RelationshipStatus.ENDED);
		for (AppUser caller : new AppUser[] { endedCoach, unrelated, admin, other }) {
			summary(caller, client.getId()).andExpect(status().isNotFound())
				.andExpect(jsonPath("$.code").value("CLIENT_NOT_FOUND"));
		}
	}

}
