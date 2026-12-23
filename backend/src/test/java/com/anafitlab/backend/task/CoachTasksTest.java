package com.anafitlab.backend.task;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.sql.Timestamp;
import java.time.Instant;
import java.time.LocalDate;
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
import com.anafitlab.backend.support.RowLockRace;
import com.anafitlab.backend.support.TestFixtures;
import com.jayway.jsonpath.JsonPath;

class CoachTasksTest extends IntegrationTestBase {

	/** 23 December in Bucharest (UTC+2); the default client timezone here. */
	private static final Instant NOW = Instant.parse("2026-12-23T12:00:00Z");

	/** Still 22 December in Honolulu (UTC-10), already the 23rd in Bucharest. */
	private static final Instant HONOLULU_EVENING = Instant.parse("2026-12-23T08:30:00Z");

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

	@Autowired
	DataSource dataSource;

	private AppUser coach;
	private AppUser client;
	private CoachClient link;

	@BeforeEach
	void coachWithActiveClient() {
		testClock.set(NOW);
		coach = coach("coach@example.com", "Ana");
		client = client("client@example.com", "Europe/Bucharest");
		link = fixtures.link(coach, client, RelationshipStatus.ACTIVE);
	}

	private AppUser coach(String email, String firstName) {
		return fixtures.user(Role.COACH, UserStatus.ACTIVE, email, firstName, "Coach");
	}

	private AppUser client(String email, String timezone) {
		AppUser user = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, email);
		jdbc.update("UPDATE app_user SET timezone = ? WHERE id = ?", timezone, user.getId());
		return user;
	}

	private void changeStatus(CoachClient relationship, RelationshipStatus status) {
		relationship.setStatus(status);
		if (status == RelationshipStatus.ENDED) {
			relationship.setEndedAt(NOW);
		}
		links.save(relationship);
	}

	private UUID insertTask(AppUser of, AppUser author, String title, String dueDate, String status, Instant createdAt,
			Instant completedAt, Instant updatedAt) {
		UUID id = UUID.randomUUID();
		jdbc.update("""
				INSERT INTO task (id, client_id, coach_id, title, due_date, status, completed_at, created_at, updated_at)
				VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)""", id, of.getId(), author.getId(), title,
				dueDate == null ? null : LocalDate.parse(dueDate), status,
				completedAt == null ? null : Timestamp.from(completedAt), Timestamp.from(createdAt),
				Timestamp.from(updatedAt));
		return id;
	}

	private UUID openTask(String title, String dueDate) {
		return insertTask(client, coach, title, dueDate, "OPEN", CREATED, null, CREATED);
	}

	private int openCount() {
		return jdbc.queryForObject("SELECT count(*) FROM task WHERE client_id = ? AND status = 'OPEN'", Integer.class,
				client.getId());
	}

	private static String body(String title, String description, String dueDate) {
		return "{\"title\":" + json(title) + ",\"description\":" + json(description) + ",\"dueDate\":" + json(dueDate)
				+ "}";
	}

	private static String json(String value) {
		return value == null ? "null" : "\"" + value + "\"";
	}

	private ResultActions send(MockHttpServletRequestBuilder request, AppUser actor) throws Exception {
		return mockMvc.perform(request.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor)));
	}

	private ResultActions create(AppUser actor, AppUser of, String body) throws Exception {
		return send(post("/api/v1/clients/{id}/tasks", of.getId()).contentType(MediaType.APPLICATION_JSON)
			.content(body), actor);
	}

	private ResultActions update(AppUser actor, AppUser of, UUID task, String body) throws Exception {
		return send(put("/api/v1/clients/{id}/tasks/{t}", of.getId(), task).contentType(MediaType.APPLICATION_JSON)
			.content(body), actor);
	}

	private ResultActions cancel(AppUser actor, AppUser of, UUID task) throws Exception {
		return send(post("/api/v1/clients/{id}/tasks/{t}/cancel", of.getId(), task), actor);
	}

	private ResultActions open(AppUser actor, AppUser of) throws Exception {
		return send(get("/api/v1/clients/{id}/tasks", of.getId()), actor);
	}

	private ResultActions history(AppUser actor, AppUser of, String query) throws Exception {
		return send(get("/api/v1/clients/" + of.getId() + "/tasks/history" + query), actor);
	}

	private static void expectCode(ResultActions result, int status, String code) throws Exception {
		result.andExpect(status().is(status)).andExpect(jsonPath("$.code").value(code));
	}

	private static void expectField(ResultActions result, String field, String code) throws Exception {
		result.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("VALIDATION_FAILED"))
			.andExpect(jsonPath("$.errors[0].field").value(field))
			.andExpect(jsonPath("$.errors[0].code").value(code));
	}

	@Test
	void coachCreatesTask() throws Exception {
		String response = create(coach, client, body("  Send measurements  ", "  ", "2026-12-26"))
			.andExpect(status().isCreated())
			.andExpect(jsonPath("$.title").value("Send measurements"))
			.andExpect(jsonPath("$.description").value(nullValue()))
			.andExpect(jsonPath("$.dueDate").value("2026-12-26"))
			.andExpect(jsonPath("$.status").value("OPEN"))
			.andExpect(jsonPath("$.overdue").value(false))
			.andExpect(jsonPath("$.completedAt").value(nullValue()))
			.andExpect(jsonPath("$.createdAt").isNotEmpty())
			.andExpect(jsonPath("$.coach.id").value(coach.getId().toString()))
			.andExpect(jsonPath("$.coach.firstName").value("Ana"))
			.andExpect(jsonPath("$.coach.lastName").value("Coach"))
			.andExpect(jsonPath("$.editable").value(true))
			.andReturn()
			.getResponse()
			.getContentAsString();

		Map<String, Object> row = jdbc.queryForMap("SELECT * FROM task WHERE id = ?",
				UUID.fromString(JsonPath.read(response, "$.id")));
		assertThat(row.get("client_id")).isEqualTo(client.getId());
		assertThat(row.get("coach_id")).isEqualTo(coach.getId());
		assertThat(row.get("title")).isEqualTo("Send measurements");
		assertThat(row.get("description")).isNull();
		assertThat(row.get("status")).isEqualTo("OPEN");
		assertThat(row.get("completed_at")).isNull();
	}

	@Test
	void validationErrors() throws Exception {
		expectField(create(coach, client, body("", null, null)), "title", "REQUIRED");
		expectField(create(coach, client, body("   ", null, null)), "title", "REQUIRED");
		expectField(create(coach, client, "{}"), "title", "REQUIRED");
		expectField(create(coach, client, body("x".repeat(201), null, null)), "title", "TOO_LONG");
		expectField(create(coach, client, body("Ok", "x".repeat(2001), null)), "description", "TOO_LONG");
		expectField(create(coach, client, body("Ok", null, "2026-12-22")), "dueDate", "DUE_DATE_IN_PAST");
		assertThat(openCount()).isZero();

		// The limits count characters (code points) after trimming.
		create(coach, client, body("  " + "😀".repeat(200) + "  ", "x".repeat(2000), "2026-12-23"))
			.andExpect(status().isCreated());
	}

	@Test
	void dueDateUsesClientToday() throws Exception {
		testClock.set(HONOLULU_EVENING);
		AppUser honolulu = client("honolulu@example.com", "Pacific/Honolulu");
		fixtures.link(coach, honolulu, RelationshipStatus.ACTIVE);

		create(coach, honolulu, body("Ok", null, "2026-12-22")).andExpect(status().isCreated())
			.andExpect(jsonPath("$.overdue").value(false));
		expectField(create(coach, client, body("Late", null, "2026-12-22")), "dueDate", "DUE_DATE_IN_PAST");
	}

	@Test
	void fiftyFirstOpenTaskRejected() throws Exception {
		for (int i = 0; i < 49; i++) {
			openTask("Task " + i, null);
		}
		insertTask(client, coach, "Done", null, "DONE", CREATED, NOW, NOW);
		insertTask(client, coach, "Cancelled", null, "CANCELLED", CREATED, null, NOW);

		create(coach, client, body("Fiftieth", null, null)).andExpect(status().isCreated());
		expectCode(create(coach, client, body("Too many", null, null)), 409, "TOO_MANY_OPEN_TASKS");
		assertThat(openCount()).isEqualTo(50);
	}

	@Test
	void concurrentCreatesRespectLimit() throws Exception {
		for (int i = 0; i < 49; i++) {
			openTask("Task " + i, null);
		}
		List<Integer> statuses = new CopyOnWriteArrayList<>();
		Runnable contender = () -> {
			try {
				statuses.add(create(coach, client, body("Racer", null, null)).andReturn().getResponse().getStatus());
			}
			catch (Exception e) {
				throw new IllegalStateException(e);
			}
		};

		List<Throwable> outcomes = RowLockRace.runAll(dataSource, "SELECT id FROM coach_client WHERE id = ? FOR UPDATE",
				link.getId(), contender, contender);

		assertThat(outcomes).containsOnlyNulls();
		assertThat(statuses).containsExactlyInAnyOrder(201, 409);
		assertThat(openCount()).isEqualTo(50);
	}

	@Test
	void pausedEndedOtherCoachOtherClient() throws Exception {
		AppUser stranger = coach("stranger@example.com", "Ion");
		AppUser secondClient = client("second@example.com", "Europe/Bucharest");
		fixtures.link(coach, secondClient, RelationshipStatus.ACTIVE);
		UUID task = openTask("Mine", null);
		String body = body("Changed", null, null);

		expectCode(create(stranger, client, body), 404, "CLIENT_NOT_FOUND");
		expectCode(update(stranger, client, task, body), 404, "CLIENT_NOT_FOUND");
		expectCode(cancel(stranger, client, task), 404, "CLIENT_NOT_FOUND");
		expectCode(create(client, client, body), 404, "CLIENT_NOT_FOUND");
		expectCode(update(client, client, task, body), 404, "CLIENT_NOT_FOUND");
		expectCode(cancel(client, client, task), 404, "CLIENT_NOT_FOUND");
		expectCode(update(coach, secondClient, task, body), 404, "TASK_NOT_FOUND");
		expectCode(cancel(coach, secondClient, task), 404, "TASK_NOT_FOUND");
		expectCode(update(coach, client, UUID.randomUUID(), body), 404, "TASK_NOT_FOUND");

		changeStatus(link, RelationshipStatus.PAUSED);
		expectCode(create(coach, client, body), 404, "CLIENT_NOT_FOUND");
		expectCode(update(coach, client, task, body), 404, "CLIENT_NOT_FOUND");
		expectCode(cancel(coach, client, task), 404, "CLIENT_NOT_FOUND");

		changeStatus(link, RelationshipStatus.ENDED);
		expectCode(create(coach, client, body), 404, "CLIENT_NOT_FOUND");
		expectCode(update(coach, client, task, body), 404, "CLIENT_NOT_FOUND");
		expectCode(cancel(coach, client, task), 404, "CLIENT_NOT_FOUND");
		expectCode(open(coach, client), 404, "CLIENT_NOT_FOUND");
		expectCode(history(coach, client, ""), 404, "CLIENT_NOT_FOUND");
		assertThat(jdbc.queryForList("SELECT title || ':' || status FROM task", String.class))
			.containsExactly("Mine:OPEN");
	}

	@Test
	void updateOnlyOwnOpen() throws Exception {
		UUID task = openTask("Old", null);
		update(coach, client, task, body(" New ", " Details ", "2026-12-30")).andExpect(status().isOk())
			.andExpect(jsonPath("$.id").value(task.toString()))
			.andExpect(jsonPath("$.title").value("New"))
			.andExpect(jsonPath("$.description").value("Details"))
			.andExpect(jsonPath("$.dueDate").value("2026-12-30"))
			.andExpect(jsonPath("$.editable").value(true));
		open(coach, client).andExpect(jsonPath("$[0].title").value("New"))
			.andExpect(jsonPath("$[0].description").value("Details"));

		UUID done = insertTask(client, coach, "Done", null, "DONE", CREATED, NOW, NOW);
		UUID cancelled = insertTask(client, coach, "Cancelled", null, "CANCELLED", CREATED, null, NOW);
		expectCode(update(coach, client, done, body("X", null, null)), 409, "TASK_NOT_OPEN");
		expectCode(update(coach, client, cancelled, body("X", null, null)), 409, "TASK_NOT_OPEN");

		changeStatus(link, RelationshipStatus.ENDED);
		AppUser newCoach = coach("new@example.com", "Ion");
		fixtures.link(newCoach, client, RelationshipStatus.ACTIVE);
		open(newCoach, client).andExpect(status().isOk())
			.andExpect(jsonPath("$[0].coach.firstName").value("Ana"))
			.andExpect(jsonPath("$[0].editable").value(false));
		expectCode(update(newCoach, client, task, body("X", null, null)), 404, "TASK_NOT_FOUND");
		expectCode(cancel(newCoach, client, task), 404, "TASK_NOT_FOUND");
	}

	@Test
	void updateKeepsPastDueDateIfUnchanged() throws Exception {
		UUID task = openTask("Overdue", "2026-12-20");

		update(coach, client, task, body("Still overdue", null, "2026-12-20")).andExpect(status().isOk())
			.andExpect(jsonPath("$.overdue").value(true));
		expectField(update(coach, client, task, body("Moved", null, "2026-12-21")), "dueDate", "DUE_DATE_IN_PAST");
		update(coach, client, task, body("No due day", null, null)).andExpect(status().isOk())
			.andExpect(jsonPath("$.dueDate").value(nullValue()));
		expectField(update(coach, client, task, body("", null, null)), "title", "REQUIRED");
	}

	@Test
	void cancelOpenOnly() throws Exception {
		UUID task = openTask("Mistake", "2026-12-20");

		cancel(coach, client, task).andExpect(status().isOk())
			.andExpect(jsonPath("$.status").value("CANCELLED"))
			.andExpect(jsonPath("$.overdue").value(false))
			.andExpect(jsonPath("$.editable").value(false));
		expectCode(cancel(coach, client, task), 409, "TASK_NOT_OPEN");

		UUID done = insertTask(client, coach, "Done", null, "DONE", CREATED, NOW, NOW);
		expectCode(cancel(coach, client, done), 409, "TASK_NOT_OPEN");
	}

	@Test
	void cancelWaitsForConcurrentTick() throws Exception {
		UUID task = openTask("Raced", null);
		List<Integer> statuses = new CopyOnWriteArrayList<>();

		RowLockRace.run(dataSource, "SELECT id FROM task WHERE id = ? FOR UPDATE",
				"UPDATE task SET status = 'DONE', completed_at = now() WHERE id = ?", task, () -> {
					try {
						statuses.add(cancel(coach, client, task).andReturn().getResponse().getStatus());
					}
					catch (Exception e) {
						throw new IllegalStateException(e);
					}
				});

		assertThat(statuses).containsExactly(409);
	}

	@Test
	void openListOrder() throws Exception {
		insertTask(client, coach, "older", null, "OPEN", CREATED, null, CREATED);
		insertTask(client, coach, "late due", "2026-12-30", "OPEN", CREATED, null, CREATED);
		insertTask(client, coach, "newer", null, "OPEN", CREATED.plusSeconds(60), null, CREATED);
		insertTask(client, coach, "early due", "2026-12-25", "OPEN", CREATED, null, CREATED);
		insertTask(client, coach, "done", "2026-12-24", "DONE", CREATED, NOW, NOW);
		insertTask(client, coach, "cancelled", "2026-12-24", "CANCELLED", CREATED, null, NOW);

		open(coach, client).andExpect(status().isOk())
			.andExpect(jsonPath("$[*].title", contains("early due", "late due", "newer", "older")));
	}

	@Test
	void historyOrderAndPaging() throws Exception {
		Instant t1 = Instant.parse("2026-12-10T10:00:00Z");
		Instant t2 = Instant.parse("2026-12-11T10:00:00Z");
		Instant t3 = Instant.parse("2026-12-12T10:00:00Z");
		insertTask(client, coach, "done t1", null, "DONE", CREATED, t1, NOW);
		insertTask(client, coach, "cancelled t2", null, "CANCELLED", CREATED, null, t2);
		insertTask(client, coach, "done t3", null, "DONE", CREATED, t3, t3);
		openTask("open", null);

		history(coach, client, "?size=2").andExpect(status().isOk())
			.andExpect(jsonPath("$.items[*].title", contains("done t3", "cancelled t2")))
			.andExpect(jsonPath("$.items[0].completedAt").value("2026-12-12T10:00:00Z"))
			.andExpect(jsonPath("$.items[0].editable").value(false))
			.andExpect(jsonPath("$.page").value(0))
			.andExpect(jsonPath("$.size").value(2))
			.andExpect(jsonPath("$.totalItems").value(3))
			.andExpect(jsonPath("$.totalPages").value(2));
		history(coach, client, "?size=2&page=1").andExpect(jsonPath("$.items[*].title", contains("done t1")));
		history(coach, client, "").andExpect(jsonPath("$.size").value(20))
			.andExpect(jsonPath("$.items", hasSize(3)));
		history(coach, client, "?size=50").andExpect(status().isOk());
		expectCode(history(coach, client, "?size=51"), 400, "VALIDATION_FAILED");
		expectCode(history(coach, client, "?size=0"), 400, "VALIDATION_FAILED");
		expectCode(history(coach, client, "?page=-1"), 400, "VALIDATION_FAILED");
	}

	@Test
	void overdueAroundClientMidnight() throws Exception {
		AppUser honolulu = client("honolulu@example.com", "Pacific/Honolulu");
		fixtures.link(coach, honolulu, RelationshipStatus.ACTIVE);
		openTask("Bucharest", "2026-12-22");
		insertTask(honolulu, coach, "Honolulu", "2026-12-22", "OPEN", CREATED, null, CREATED);

		open(coach, client).andExpect(jsonPath("$[0].overdue").value(true));
		testClock.set(HONOLULU_EVENING);
		open(coach, honolulu).andExpect(jsonPath("$[0].overdue").value(false));
	}

	@Test
	void pausedCoachReadsEditableFalse() throws Exception {
		openTask("Task", null);
		changeStatus(link, RelationshipStatus.PAUSED);

		open(coach, client).andExpect(status().isOk())
			.andExpect(jsonPath("$", hasSize(1)))
			.andExpect(jsonPath("$[0].editable").value(false));
		history(coach, client, "").andExpect(status().isOk());
	}

	@Test
	void clientReadsOwnListOnly() throws Exception {
		AppUser other = client("other@example.com", "Europe/Bucharest");
		openTask("Task", null);
		insertTask(client, coach, "Done", null, "DONE", CREATED, NOW, NOW);

		open(client, client).andExpect(status().isOk())
			.andExpect(jsonPath("$", hasSize(1)))
			.andExpect(jsonPath("$[0].coach.firstName").value("Ana"));
		history(client, client, "").andExpect(status().isOk()).andExpect(jsonPath("$.items", hasSize(1)));
		expectCode(open(other, client), 404, "CLIENT_NOT_FOUND");
		expectCode(history(other, client, ""), 404, "CLIENT_NOT_FOUND");

		changeStatus(link, RelationshipStatus.ENDED);
		open(client, client).andExpect(status().isOk()).andExpect(jsonPath("$", hasSize(1)));
	}

	@Test
	void adminForbidden() throws Exception {
		AppUser admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "admin@example.com");

		open(admin, client).andExpect(status().isForbidden());
		history(admin, client, "").andExpect(status().isForbidden());
		create(admin, client, body("Task", null, null)).andExpect(status().isForbidden());
		mockMvc.perform(get("/api/v1/clients/{id}/tasks", client.getId())).andExpect(status().isUnauthorized());
	}

}
