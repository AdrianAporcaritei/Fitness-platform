package com.anafitlab.backend.task;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.CopyOnWriteArrayList;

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
import com.anafitlab.backend.client.entity.CoachClient;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.client.repository.CoachClientRepository;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.MutableClock;
import com.anafitlab.backend.support.NotificationRows;
import com.anafitlab.backend.support.RowLockRace;
import com.anafitlab.backend.support.TestFixtures;
import com.jayway.jsonpath.JsonPath;

class ClientTasksTest extends IntegrationTestBase {

	/** 23 December, 14:00 in Bucharest. */
	private static final Instant NOW = Instant.parse("2026-12-23T12:00:00Z");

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

	@Autowired
	DataSource dataSource;

	@Autowired
	NotificationRows notifications;

	private AppUser coach;
	private AppUser client;
	private CoachClient link;

	@BeforeEach
	void coachWithActiveClient() {
		testClock.set(NOW);
		coach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach@example.com", "Ana", "Coach");
		client = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "client@example.com");
		jdbc.update("UPDATE app_user SET timezone = 'Europe/Bucharest' WHERE id = ?", client.getId());
		link = fixtures.link(coach, client, RelationshipStatus.ACTIVE);
	}

	@Test
	void clientTicksAndUndoes() throws Exception {
		UUID task = create("Measure", null);

		tick(client, client, task).andExpect(status().isOk())
			.andExpect(jsonPath("$.status").value("DONE"))
			.andExpect(jsonPath("$.completedAt").value(NOW.toString()))
			.andExpect(jsonPath("$.editable").value(true));
		history(client).andExpect(jsonPath("$.items[0].editable").value(true));
		history(coach).andExpect(jsonPath("$.items[0].editable").value(false));

		undo(client, client, task).andExpect(status().isOk())
			.andExpect(jsonPath("$.status").value("OPEN"))
			.andExpect(jsonPath("$.completedAt").value(nullValue()))
			.andExpect(jsonPath("$.editable").value(true));
		assertThat(row(task).get("completed_at")).isNull();
	}

	@Test
	void tickTwiceKeepsFirstCompletedAt() throws Exception {
		UUID task = create("Measure", null);
		tick(client, client, task).andExpect(status().isOk());
		markRead(coach);
		testClock.advance(Duration.ofHours(1));

		tick(client, client, task).andExpect(status().isOk())
			.andExpect(jsonPath("$.completedAt").value(NOW.toString()));

		assertThat(notifications.forUser(coach.getId())).singleElement()
			.satisfies(n -> assertThat(n.get("read_at")).isNotNull());
	}

	@Test
	void tickWaitingForConcurrentTickIsNoOp() throws Exception {
		UUID task = create("Raced", null);
		List<Integer> statuses = new CopyOnWriteArrayList<>();

		RowLockRace.run(dataSource, "SELECT id FROM task WHERE id = ? FOR UPDATE",
				"UPDATE task SET status = 'DONE', completed_at = now() WHERE id = ?", task, () -> {
					try {
						statuses.add(tick(client, client, task).andReturn().getResponse().getStatus());
					}
					catch (Exception e) {
						throw new IllegalStateException(e);
					}
				});

		assertThat(statuses).containsExactly(200);
		assertThat(notifications.forUser(coach.getId())).isEmpty();
	}

	@Test
	void tickWaitingForConcurrentPauseIs404() throws Exception {
		UUID task = create("Raced", null);
		List<Integer> statuses = new CopyOnWriteArrayList<>();

		RowLockRace.run(dataSource, "SELECT id FROM coach_client WHERE id = ? FOR UPDATE",
				"UPDATE coach_client SET status = 'PAUSED' WHERE id = ?", link.getId(), () -> {
					try {
						statuses.add(tick(client, client, task).andReturn().getResponse().getStatus());
					}
					catch (Exception e) {
						throw new IllegalStateException(e);
					}
				});

		assertThat(statuses).containsExactly(404);
		assertThat(row(task).get("status")).isEqualTo("OPEN");
		assertThat(notifications.forUser(coach.getId())).isEmpty();
	}

	@Test
	void undoWaitingForConcurrentPauseIs404() throws Exception {
		UUID task = create("Raced", null);
		tick(client, client, task).andExpect(status().isOk());
		List<Integer> statuses = new CopyOnWriteArrayList<>();

		RowLockRace.run(dataSource, "SELECT id FROM coach_client WHERE id = ? FOR UPDATE",
				"UPDATE coach_client SET status = 'PAUSED' WHERE id = ?", link.getId(), () -> {
					try {
						statuses.add(undo(client, client, task).andReturn().getResponse().getStatus());
					}
					catch (Exception e) {
						throw new IllegalStateException(e);
					}
				});

		assertThat(statuses).containsExactly(404);
		assertThat(row(task).get("status")).isEqualTo("DONE");
	}

	@Test
	void undoOpenIsNoOp() throws Exception {
		UUID task = create("Measure", null);

		undo(client, client, task).andExpect(status().isOk()).andExpect(jsonPath("$.status").value("OPEN"));
		assertThat(notifications.forUser(coach.getId())).isEmpty();
	}

	@Test
	void undoIgnoresTheOpenLimit() throws Exception {
		UUID task = create("Done", null);
		tick(client, client, task).andExpect(status().isOk());
		for (int i = 0; i < 50; i++) {
			create("Task " + i, null);
		}

		undo(client, client, task).andExpect(status().isOk()).andExpect(jsonPath("$.status").value("OPEN"));
	}

	@Test
	void cancelledCannotBeTickedOrUndone() throws Exception {
		UUID task = create("Mistake", null);
		cancel(task);

		expectCode(tick(client, client, task), 409, "TASK_NOT_OPEN");
		expectCode(undo(client, client, task), 409, "TASK_NOT_OPEN");
		history(client).andExpect(jsonPath("$.items[0].editable").value(false));
	}

	@Test
	void pausedClientCannotTick() throws Exception {
		UUID task = create("Measure", null);
		UUID done = create("Done", null);
		tick(client, client, done).andExpect(status().isOk());
		changeStatus(link, RelationshipStatus.PAUSED);

		expectCode(tick(client, client, task), 404, "TASK_NOT_FOUND");
		expectCode(undo(client, client, done), 404, "TASK_NOT_FOUND");
		open(client).andExpect(jsonPath("$[0].editable").value(false));
		history(client).andExpect(jsonPath("$.items[0].editable").value(false));
		assertThat(row(task).get("status")).isEqualTo("OPEN");
		assertThat(row(done).get("status")).isEqualTo("DONE");
	}

	@Test
	void formerCoachTaskIsReadOnlyForBoth() throws Exception {
		UUID task = create("From Ana", null);
		changeStatus(link, RelationshipStatus.ENDED);

		// Without any coach the client still reads, but cannot tick.
		open(client).andExpect(jsonPath("$[0].editable").value(false));
		expectCode(tick(client, client, task), 404, "TASK_NOT_FOUND");

		AppUser newCoach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "new@example.com", "Ion", "Coach");
		fixtures.link(newCoach, client, RelationshipStatus.ACTIVE);

		open(client).andExpect(jsonPath("$[0].coach.firstName").value("Ana"))
			.andExpect(jsonPath("$[0].editable").value(false));
		expectCode(tick(client, client, task), 404, "TASK_NOT_FOUND");
		expectCode(undo(client, client, task), 404, "TASK_NOT_FOUND");
		open(newCoach).andExpect(jsonPath("$[0].coach.firstName").value("Ana"))
			.andExpect(jsonPath("$[0].editable").value(false));
		expectCode(send(put("/api/v1/clients/{id}/tasks/{t}", client.getId(), task)
			.contentType(MediaType.APPLICATION_JSON)
			.content("{\"title\":\"X\"}"), newCoach), 404, "TASK_NOT_FOUND");
	}

	@Test
	void coachCannotTick() throws Exception {
		UUID task = create("Measure", null);

		expectCode(tick(coach, client, task), 404, "TASK_NOT_FOUND");
		expectCode(undo(coach, client, task), 404, "TASK_NOT_FOUND");
		AppUser admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "admin@example.com");
		tick(admin, client, task).andExpect(status().isForbidden());
		undo(admin, client, task).andExpect(status().isForbidden());
		assertThat(row(task).get("status")).isEqualTo("OPEN");
	}

	@Test
	void otherClientsTaskIs404() throws Exception {
		UUID task = create("Measure", null);
		AppUser other = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "other@example.com");
		fixtures.link(coach, other, RelationshipStatus.ACTIVE);

		expectCode(tick(other, other, task), 404, "TASK_NOT_FOUND");
		expectCode(undo(other, other, task), 404, "TASK_NOT_FOUND");
		expectCode(tick(other, client, task), 404, "TASK_NOT_FOUND");
		expectCode(tick(client, client, UUID.randomUUID()), 404, "TASK_NOT_FOUND");
		assertThat(row(task).get("status")).isEqualTo("OPEN");
	}

	@Test
	void createNotifiesClient() throws Exception {
		UUID dated = create("Blood test", "2026-12-26");
		testClock.advance(Duration.ofSeconds(1));
		UUID undated = create("Measure", null);

		List<Map<String, Object>> rows = notifications.forUser(client.getId());
		assertThat(rows).extracting(n -> n.get("type")).containsExactly("TASK_ASSIGNED", "TASK_ASSIGNED");
		assertThat(rows).extracting(n -> n.get("related_user_id")).containsOnly(coach.getId());
		assertThat(rows).extracting(n -> n.get("payload")).containsExactly(
				Map.of("taskId", undated.toString(), "title", "Measure"),
				Map.of("taskId", dated.toString(), "title", "Blood test", "dueDate", "2026-12-26"));
		assertThat(notifications.forUser(coach.getId())).isEmpty();
	}

	@Test
	void ticksGroupedPerClientDay() throws Exception {
		UUID first = create("First", null);
		UUID second = create("Second", null);
		UUID third = create("Third", null);

		tick(client, client, first).andExpect(status().isOk());
		markRead(coach);
		testClock.advance(Duration.ofHours(1));
		tick(client, client, second).andExpect(status().isOk());

		assertThat(notifications.forUser(coach.getId())).singleElement().satisfies(n -> {
			assertThat(n.get("type")).isEqualTo("TASK_COMPLETED");
			assertThat(n.get("related_user_id")).isEqualTo(client.getId());
			assertThat(n.get("payload")).isEqualTo(Map.of("taskId", second.toString(), "title", "Second"));
			assertThat(n.get("read_at")).isNull();
		});

		// 22:30 UTC is already the 24th in Bucharest.
		testClock.set(Instant.parse("2026-12-23T22:30:00Z"));
		tick(client, client, third).andExpect(status().isOk());
		assertThat(notifications.forUser(coach.getId())).hasSize(2);
		assertThat(jdbc.queryForList("SELECT group_key FROM notification WHERE user_id = ? ORDER BY group_key",
				String.class, coach.getId()))
			.containsExactly("TASK_COMPLETED:" + client.getId() + ":2026-12-23",
					"TASK_COMPLETED:" + client.getId() + ":2026-12-24");
	}

	@Test
	void editCancelUndoNotifyNobody() throws Exception {
		UUID edited = create("Edited", null);
		UUID cancelled = create("Cancelled", null);
		UUID ticked = create("Ticked", null);

		send(put("/api/v1/clients/{id}/tasks/{t}", client.getId(), edited).contentType(MediaType.APPLICATION_JSON)
			.content("{\"title\":\"Changed\"}"), coach).andExpect(status().isOk());
		cancel(cancelled);
		tick(client, client, ticked).andExpect(status().isOk());
		undo(client, client, ticked).andExpect(status().isOk());

		assertThat(notifications.forUser(coach.getId())).extracting(n -> n.get("type"))
			.containsExactly("TASK_COMPLETED");
		assertThat(notifications.forUser(client.getId())).extracting(n -> n.get("type"))
			.containsExactly("TASK_ASSIGNED", "TASK_ASSIGNED", "TASK_ASSIGNED");
	}

	private UUID create(String title, String dueDate) throws Exception {
		String body = "{\"title\":\"" + title + "\"" + (dueDate == null ? "" : ",\"dueDate\":\"" + dueDate + "\"")
				+ "}";
		String response = send(post("/api/v1/clients/{id}/tasks", client.getId())
			.contentType(MediaType.APPLICATION_JSON)
			.content(body), coach).andExpect(status().isCreated()).andReturn().getResponse().getContentAsString();
		return UUID.fromString(JsonPath.read(response, "$.id"));
	}

	private void cancel(UUID task) throws Exception {
		send(post("/api/v1/clients/{id}/tasks/{t}/cancel", client.getId(), task), coach).andExpect(status().isOk());
	}

	private ResultActions tick(AppUser actor, AppUser of, UUID task) throws Exception {
		return send(put("/api/v1/clients/{id}/tasks/{t}/done", of.getId(), task), actor);
	}

	private ResultActions undo(AppUser actor, AppUser of, UUID task) throws Exception {
		return send(delete("/api/v1/clients/{id}/tasks/{t}/done", of.getId(), task), actor);
	}

	private ResultActions open(AppUser actor) throws Exception {
		return send(get("/api/v1/clients/{id}/tasks", client.getId()), actor).andExpect(status().isOk());
	}

	private ResultActions history(AppUser actor) throws Exception {
		return send(get("/api/v1/clients/{id}/tasks/history", client.getId()), actor).andExpect(status().isOk());
	}

	private ResultActions send(MockHttpServletRequestBuilder request, AppUser actor) throws Exception {
		return mockMvc.perform(request.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor)));
	}

	private static void expectCode(ResultActions result, int status, String code) throws Exception {
		result.andExpect(status().is(status)).andExpect(jsonPath("$.code").value(code));
	}

	private Map<String, Object> row(UUID task) {
		return jdbc.queryForMap("SELECT * FROM task WHERE id = ?", task);
	}

	private void markRead(AppUser user) {
		jdbc.update("UPDATE notification SET read_at = now() WHERE user_id = ?", user.getId());
	}

	private void changeStatus(CoachClient relationship, RelationshipStatus status) {
		relationship.setStatus(status);
		if (status == RelationshipStatus.ENDED) {
			relationship.setEndedAt(NOW);
		}
		links.save(relationship);
	}

}
