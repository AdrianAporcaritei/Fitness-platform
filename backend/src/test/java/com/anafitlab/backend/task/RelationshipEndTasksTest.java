package com.anafitlab.backend.task;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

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
import com.anafitlab.backend.client.entity.CoachClient;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.client.repository.CoachClientRepository;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.MutableClock;
import com.anafitlab.backend.support.TestFixtures;

/** Ending a relationship cancels that coach's open tasks for that client (decision #59). */
class RelationshipEndTasksTest extends IntegrationTestBase {

	private static final Instant NOW = Instant.parse("2026-12-23T12:00:00Z");

	private static final Instant CREATED = Instant.parse("2026-12-01T10:00:00Z");

	@Autowired
	MockMvc mockMvc;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	CoachClientRepository links;

	@Autowired
	MutableClock testClock;

	@Autowired
	JdbcTemplate jdbc;

	private AppUser coach;
	private AppUser client;
	private CoachClient link;

	@BeforeEach
	void tasksFromTwoCoaches() {
		testClock.set(NOW);
		coach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach@example.com");
		client = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "client@example.com");
		link = fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		AppUser otherClient = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "other@example.com");
		fixtures.link(coach, otherClient, RelationshipStatus.ACTIVE);
		AppUser otherCoach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "other-coach@example.com");

		insertTask(client, coach, "open 1", "OPEN");
		insertTask(client, coach, "open 2", "OPEN");
		insertTask(client, coach, "done", "DONE");
		insertTask(client, otherCoach, "other coach", "OPEN");
		insertTask(otherClient, coach, "other client", "OPEN");
	}

	private void insertTask(AppUser of, AppUser author, String title, String status) {
		jdbc.update("""
				INSERT INTO task (id, client_id, coach_id, title, status, completed_at, created_at, updated_at)
				VALUES (?, ?, ?, ?, ?, ?, ?, ?)""", UUID.randomUUID(), of.getId(), author.getId(), title, status,
				"DONE".equals(status) ? Timestamp.from(CREATED) : null, Timestamp.from(CREATED),
				Timestamp.from(CREATED));
	}

	private List<String> tasks() {
		return jdbc.queryForList("SELECT title || ':' || status FROM task", String.class);
	}

	private ResultActions send(MockHttpServletRequestBuilder request, AppUser actor) throws Exception {
		return mockMvc.perform(request.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor)));
	}

	private void coachSets(String target) throws Exception {
		send(patch("/api/v1/coach/clients/{id}/relationship", client.getId()).contentType(MediaType.APPLICATION_JSON)
			.content("{\"status\":\"" + target + "\"}"), coach)
			.andExpect(status().isOk());
	}

	private void assertOnlyOwnOpenCancelled() {
		assertThat(tasks()).containsExactlyInAnyOrder("open 1:CANCELLED", "open 2:CANCELLED", "done:DONE",
				"other coach:OPEN", "other client:OPEN");
		assertThat(jdbc.queryForObject(
				"SELECT count(*) FROM task WHERE status = 'CANCELLED' AND completed_at IS NULL AND updated_at = ?",
				Integer.class, Timestamp.from(NOW)))
			.isEqualTo(2);
		assertThat(jdbc.queryForObject("SELECT count(*) FROM notification", Integer.class)).isZero();
	}

	@Test
	void coachEndingCancelsOwnOpenTasks() throws Exception {
		coachSets("ENDED");

		assertOnlyOwnOpenCancelled();
	}

	@Test
	void clientLeavingCancelsThatCoachsOpenTasks() throws Exception {
		send(delete("/api/v1/me/coach"), client).andExpect(status().is2xxSuccessful());

		assertOnlyOwnOpenCancelled();
	}

	@Test
	void endingAfterPauseCancels() throws Exception {
		coachSets("PAUSED");
		coachSets("ENDED");

		assertOnlyOwnOpenCancelled();
	}

	@Test
	void pausingCancelsNothing() throws Exception {
		coachSets("PAUSED");

		assertThat(tasks()).containsExactlyInAnyOrder("open 1:OPEN", "open 2:OPEN", "done:DONE", "other coach:OPEN",
				"other client:OPEN");
	}

	@Test
	void newCoachHasTheFullOpenLimit() throws Exception {
		jdbc.update("DELETE FROM task WHERE title = 'other coach'");
		for (int i = 0; i < 48; i++) {
			insertTask(client, coach, "old " + i, "OPEN");
		}
		coachSets("ENDED");
		AppUser newCoach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "new@example.com");
		fixtures.link(newCoach, client, RelationshipStatus.ACTIVE);

		for (int i = 0; i < 50; i++) {
			send(post("/api/v1/clients/{id}/tasks", client.getId()).contentType(MediaType.APPLICATION_JSON)
				.content("{\"title\":\"new " + i + "\"}"), newCoach)
				.andExpect(status().isCreated());
		}
	}

}
