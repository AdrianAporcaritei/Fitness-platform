package com.anafitlab.backend.workout;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasSize;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNotEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Instant;
import java.util.Map;
import java.util.UUID;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.NotificationRows;
import com.anafitlab.backend.support.TestFixtures;
import com.jayway.jsonpath.JsonPath;

class ScheduledWorkoutTest extends IntegrationTestBase {

	private static final String BENCH = "e0000000-0000-4000-8000-000000000001";

	private static final String LIBRARY = "/api/v1/coach/workouts";

	private static final String BASE = "/api/v1/coach/scheduled-workouts";

	@Autowired
	NotificationRows notifications;

	@Autowired
	MockMvc mockMvc;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	JdbcTemplate jdbc;

	private AppUser coach(String email) {
		return fixtures.user(Role.COACH, UserStatus.ACTIVE, email);
	}

	private AppUser client(AppUser coach, String email, RelationshipStatus status) {
		AppUser client = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, email, "Ana", "Pop");
		fixtures.link(coach, client, status);
		return client;
	}

	private ResultActions send(AppUser actor, HttpMethod method, String path, String json) throws Exception {
		MockHttpServletRequestBuilder request = MockMvcRequestBuilders.request(method, path);
		if (actor != null) {
			request.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor));
		}
		if (json != null) {
			request.contentType(MediaType.APPLICATION_JSON).content(json);
		}
		return mockMvc.perform(request);
	}

	private static String set(String type, int reps) {
		return "{\"setType\":\"" + type + "\",\"reps\":" + reps + "}";
	}

	private static String ex(String exerciseId, String group, String... sets) {
		return "{\"exerciseId\":\"" + exerciseId + "\",\"supersetGroup\":" + group + ",\"sets\":["
				+ String.join(",", sets) + "]}";
	}

	private static String body(String name, String... exercises) {
		return "{\"name\":\"" + name + "\",\"exercises\":[" + String.join(",", exercises) + "]}";
	}

	private static String scheduled(String date, String name, String... exercises) {
		return "{\"name\":\"" + name + "\",\"scheduledDate\":" + (date == null ? "null" : "\"" + date + "\"")
				+ ",\"exercises\":[" + String.join(",", exercises) + "]}";
	}

	private String library(AppUser coach, String name) throws Exception {
		String json = body(name, ex(BENCH, "null", set("WORKING", 10), set("WORKING", 8)));
		String response = send(coach, HttpMethod.POST, LIBRARY, json).andExpect(status().isCreated()).andReturn()
			.getResponse().getContentAsString();
		return JsonPath.read(response, "$.id");
	}

	private ResultActions bookRaw(AppUser coach, String clientId, String workoutId, String date) throws Exception {
		String json = "{\"clientId\":\"" + clientId + "\",\"workoutId\":\"" + workoutId + "\""
				+ (date == null ? "" : ",\"date\":\"" + date + "\"") + "}";
		return send(coach, HttpMethod.POST, BASE, json);
	}

	private String book(AppUser coach, String clientId, String workoutId, String date) throws Exception {
		String response = bookRaw(coach, clientId, workoutId, date).andExpect(status().isCreated()).andReturn()
			.getResponse().getContentAsString();
		return JsonPath.read(response, "$.id");
	}

	private void setLink(AppUser client, String status) {
		jdbc.update("UPDATE coach_client SET status = ? WHERE client_id = ?", status, client.getId());
	}

	@Test
	void bookCopiesWorkout() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client(coach, "k@x.test", RelationshipStatus.ACTIVE);
		String libraryId = library(coach, "Push day");
		bookRaw(coach, client.getId().toString(), libraryId, "2026-11-04").andExpect(status().isCreated())
			.andExpect(jsonPath("$.id").isString())
			.andExpect(jsonPath("$.name").value("Push day"))
			.andExpect(jsonPath("$.exercises", hasSize(1)))
			.andExpect(jsonPath("$.exercises[0].exerciseId").value(BENCH))
			.andExpect(jsonPath("$.exercises[0].sets", hasSize(2)))
			.andExpect(jsonPath("$.exercises[0].sets[1].reps").value(8))
			.andExpect(jsonPath("$.scheduledDate").value("2026-11-04"))
			.andExpect(jsonPath("$.status").value("PLANNED"))
			.andExpect(jsonPath("$.relationshipStatus").value("ACTIVE"))
			.andExpect(jsonPath("$.clientId").value(client.getId().toString()))
			.andExpect(jsonPath("$.clientFirstName").value("Ana"))
			.andExpect(jsonPath("$.clientLastName").value("Pop"))
			.andExpect(jsonPath("$.createdAt").isString())
			.andExpect(jsonPath("$.updatedAt").isString());
		String id = book(coach, client.getId().toString(), libraryId, "2026-11-05");
		assertNotEquals(libraryId, id);
	}

	@Test
	void copyAndLibraryAreIndependent() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client(coach, "k@x.test", RelationshipStatus.ACTIVE);
		String libraryId = library(coach, "Push day");
		String id = book(coach, client.getId().toString(), libraryId, "2026-11-04");

		send(coach, HttpMethod.PUT, BASE + "/" + id,
				scheduled("2026-11-04", "Push day", ex(BENCH, "null", set("WORKING", 3)))).andExpect(status().isOk());
		send(coach, HttpMethod.GET, LIBRARY + "/" + libraryId, null).andExpect(status().isOk())
			.andExpect(jsonPath("$.exercises[0].sets", hasSize(2)));

		send(coach, HttpMethod.PUT, LIBRARY + "/" + libraryId,
				body("Renamed", ex(BENCH, "null", set("WORKING", 12), set("WORKING", 12), set("WORKING", 12))))
			.andExpect(status().isOk());
		send(coach, HttpMethod.GET, BASE + "/" + id, null).andExpect(status().isOk())
			.andExpect(jsonPath("$.name").value("Push day"))
			.andExpect(jsonPath("$.exercises[0].sets", hasSize(1)))
			.andExpect(jsonPath("$.exercises[0].sets[0].reps").value(3));
	}

	@Test
	void bookAcceptsDateTimeStringFromApp() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client(coach, "k@x.test", RelationshipStatus.ACTIVE);
		String libraryId = library(coach, "W");
		bookRaw(coach, client.getId().toString(), libraryId, "2026-11-04T00:00:00.000").andExpect(status().isCreated())
			.andExpect(jsonPath("$.scheduledDate").value("2026-11-04"));
		String id = book(coach, client.getId().toString(), libraryId, "2026-11-04");
		send(coach, HttpMethod.PUT, BASE + "/" + id,
				scheduled("2026-11-07T00:00:00.000", "W", ex(BENCH, "null", set("WORKING", 3)))).andExpect(status().isOk())
			.andExpect(jsonPath("$.scheduledDate").value("2026-11-07"));
	}

	@Test
	void bookRejects() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser other = coach("o@x.test");
		AppUser client = client(coach, "k@x.test", RelationshipStatus.ACTIVE);
		AppUser paused = client(coach, "p@x.test", RelationshipStatus.PAUSED);
		AppUser ended = client(coach, "e@x.test", RelationshipStatus.ENDED);
		AppUser foreign = client(other, "f@x.test", RelationshipStatus.ACTIVE);
		String libraryId = library(coach, "W");
		String otherLibrary = library(other, "X");
		String cid = client.getId().toString();

		bookRaw(coach, cid, UUID.randomUUID().toString(), "2026-11-04").andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("WORKOUT_NOT_FOUND"));
		bookRaw(coach, cid, otherLibrary, "2026-11-04").andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("WORKOUT_NOT_FOUND"));
		for (AppUser c : new AppUser[] { foreign, paused, ended }) {
			bookRaw(coach, c.getId().toString(), libraryId, "2026-11-04").andExpect(status().isNotFound())
				.andExpect(jsonPath("$.code").value("CLIENT_NOT_FOUND"));
		}
		bookRaw(coach, cid, libraryId, null).andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("VALIDATION_FAILED"));
		String bookingId = book(coach, cid, libraryId, "2026-11-04");
		bookRaw(coach, cid, bookingId, "2026-11-04").andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("WORKOUT_NOT_FOUND"));
	}

	@Test
	void pausedClientIsReadOnly() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client(coach, "k@x.test", RelationshipStatus.ACTIVE);
		String id = book(coach, client.getId().toString(), library(coach, "W"), "2026-11-04");
		setLink(client, "PAUSED");
		send(coach, HttpMethod.GET, BASE + "/" + id, null).andExpect(status().isOk())
			.andExpect(jsonPath("$.relationshipStatus").value("PAUSED"));
		send(coach, HttpMethod.PUT, BASE + "/" + id,
				scheduled("2026-11-05", "W", ex(BENCH, "null", set("WORKING", 3)))).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("WORKOUT_NOT_FOUND"));
		send(coach, HttpMethod.DELETE, BASE + "/" + id, null).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("WORKOUT_NOT_FOUND"));
	}

	@Test
	void endedClientIsHidden() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client(coach, "k@x.test", RelationshipStatus.ACTIVE);
		String id = book(coach, client.getId().toString(), library(coach, "W"), "2026-11-04");
		setLink(client, "ENDED");
		expectAllNotFound(coach, id);
	}

	@Test
	void otherCoachGets404() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser other = coach("o@x.test");
		AppUser client = client(coach, "k@x.test", RelationshipStatus.ACTIVE);
		String id = book(coach, client.getId().toString(), library(coach, "W"), "2026-11-04");
		expectAllNotFound(other, id);
	}

	private void expectAllNotFound(AppUser actor, String id) throws Exception {
		send(actor, HttpMethod.GET, BASE + "/" + id, null).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("WORKOUT_NOT_FOUND"));
		send(actor, HttpMethod.PUT, BASE + "/" + id,
				scheduled("2026-11-05", "W", ex(BENCH, "null", set("WORKING", 3)))).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("WORKOUT_NOT_FOUND"));
		send(actor, HttpMethod.DELETE, BASE + "/" + id, null).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("WORKOUT_NOT_FOUND"));
	}

	@Test
	void roles() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client(coach, "k@x.test", RelationshipStatus.ACTIVE);
		AppUser admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "a@x.test");
		String libraryId = library(coach, "W");
		String id = book(coach, client.getId().toString(), libraryId, "2026-11-04");
		for (AppUser actor : new AppUser[] { client, admin }) {
			bookRaw(actor, client.getId().toString(), libraryId, "2026-11-04").andExpect(status().isForbidden());
			send(actor, HttpMethod.GET, BASE + "/" + id, null).andExpect(status().isForbidden());
			send(actor, HttpMethod.PUT, BASE + "/" + id,
					scheduled("2026-11-05", "W", ex(BENCH, "null", set("WORKING", 3)))).andExpect(status().isForbidden());
			send(actor, HttpMethod.DELETE, BASE + "/" + id, null).andExpect(status().isForbidden());
		}
	}

	@Test
	void updateMovesAndEdits() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client(coach, "k@x.test", RelationshipStatus.ACTIVE);
		String id = book(coach, client.getId().toString(), library(coach, "W"), "2026-11-04");
		String before = send(coach, HttpMethod.GET, BASE + "/" + id, null).andReturn().getResponse().getContentAsString();
		Instant updatedBefore = Instant.parse(JsonPath.read(before, "$.updatedAt"));
		String after = send(coach, HttpMethod.PUT, BASE + "/" + id,
				scheduled("2026-11-06", "Moved", ex(BENCH, "null", set("WORKING", 3)))).andExpect(status().isOk())
			.andExpect(jsonPath("$.scheduledDate").value("2026-11-06"))
			.andExpect(jsonPath("$.name").value("Moved"))
			.andExpect(jsonPath("$.exercises[0].sets", hasSize(1)))
			.andExpect(jsonPath("$.status").value("PLANNED"))
			.andReturn().getResponse().getContentAsString();
		assertTrue(Instant.parse(JsonPath.<String>read(after, "$.updatedAt")).isAfter(updatedBefore));
	}

	@Test
	void updateValidatesContent() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client(coach, "k@x.test", RelationshipStatus.ACTIVE);
		String id = book(coach, client.getId().toString(), library(coach, "W"), "2026-11-04");
		send(coach, HttpMethod.PUT, BASE + "/" + id, scheduled("2026-11-06", "W")).andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("VALIDATION_FAILED"))
			.andExpect(jsonPath("$.errors[0].field").value("exercises"));
		send(coach, HttpMethod.PUT, BASE + "/" + id,
				scheduled("2026-11-06", "W", ex(BENCH, "null", set("WORKING", 0)))).andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[0].field").value("exercises[0].sets[0].reps"));
		send(coach, HttpMethod.PUT, BASE + "/" + id, scheduled(null, "W", ex(BENCH, "null", set("WORKING", 5))))
			.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[0].field").value("scheduledDate"));
	}

	@Test
	void coachCannotChangeStartedBooking() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client(coach, "k@x.test", RelationshipStatus.ACTIVE);
		for (String state : new String[] { "IN_PROGRESS", "SKIPPED", "COMPLETED" }) {
			String id = book(coach, client.getId().toString(), library(coach, "W"), "2026-11-04");
			jdbc.update("UPDATE workout SET status = ?, started_at = CASE WHEN ? = 'SKIPPED' THEN NULL ELSE now() END,"
					+ " completed_at = CASE WHEN ? = 'COMPLETED' THEN now() ELSE NULL END WHERE id = ?",
					state, state, state, UUID.fromString(id));
			send(coach, HttpMethod.PUT, BASE + "/" + id,
					scheduled("2026-11-06", "Changed", ex(BENCH, "null", set("WORKING", 3)))).andExpect(status().isConflict())
				.andExpect(jsonPath("$.code").value("WORKOUT_NOT_PLANNED"));
			send(coach, HttpMethod.DELETE, BASE + "/" + id, null).andExpect(status().isConflict())
				.andExpect(jsonPath("$.code").value("WORKOUT_NOT_PLANNED"));
			send(coach, HttpMethod.GET, BASE + "/" + id, null).andExpect(status().isOk())
				.andExpect(jsonPath("$.name").value("W")).andExpect(jsonPath("$.status").value(state));
		}
	}

	@Test
	void completedIsImmutable() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client(coach, "k@x.test", RelationshipStatus.ACTIVE);
		String id = book(coach, client.getId().toString(), library(coach, "W"), "2026-11-04");
		jdbc.update("UPDATE workout SET status = 'COMPLETED', started_at = now(), completed_at = now() WHERE id = ?", UUID.fromString(id));
		send(coach, HttpMethod.PUT, BASE + "/" + id,
				scheduled("2026-11-06", "Changed", ex(BENCH, "null", set("WORKING", 3)))).andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("WORKOUT_NOT_PLANNED"));
		send(coach, HttpMethod.DELETE, BASE + "/" + id, null).andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("WORKOUT_NOT_PLANNED"));
		send(coach, HttpMethod.GET, BASE + "/" + id, null).andExpect(status().isOk())
			.andExpect(jsonPath("$.name").value("W"))
			.andExpect(jsonPath("$.scheduledDate").value("2026-11-04"))
			.andExpect(jsonPath("$.status").value("COMPLETED"))
			.andExpect(jsonPath("$.exercises[0].sets", hasSize(2)));
	}

	private static String withTime(String json, String time, Integer duration) {
		String extra = (time == null ? "" : ",\"startTime\":\"" + time + "\"")
				+ (duration == null ? "" : ",\"durationMinutes\":" + duration);
		return json.substring(0, json.length() - 1) + extra + "}";
	}

	private ResultActions bookTimed(AppUser coach, String clientId, String workoutId, String time, Integer duration)
			throws Exception {
		String json = withTime("{\"clientId\":\"" + clientId + "\",\"workoutId\":\"" + workoutId
				+ "\",\"date\":\"2026-11-04\"}", time, duration);
		return send(coach, HttpMethod.POST, BASE, json);
	}

	private ResultActions putTimed(AppUser coach, String id, String time, Integer duration) throws Exception {
		return send(coach, HttpMethod.PUT, BASE + "/" + id, withTime(
				scheduled("2026-11-04", "W", ex(BENCH, "null", set("WORKING", 3))), time, duration));
	}

	@Test
	void bookWithTime() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client(coach, "k@x.test", RelationshipStatus.ACTIVE);
		String timezone = jdbc.queryForObject("SELECT timezone FROM app_user WHERE id = ?", String.class,
				client.getId());
		bookTimed(coach, client.getId().toString(), library(coach, "W"), "18:00", 60).andExpect(status().isCreated())
			.andExpect(jsonPath("$.startTime").value("18:00"))
			.andExpect(jsonPath("$.durationMinutes").value(60))
			.andExpect(jsonPath("$.clientTimezone").value(timezone));
	}

	@Test
	void bookWithHalfATime() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client(coach, "k@x.test", RelationshipStatus.ACTIVE);
		bookTimed(coach, client.getId().toString(), library(coach, "W"), "18:00", null)
			.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("VALIDATION_FAILED"))
			.andExpect(jsonPath("$.errors[0].field").value("durationMinutes"))
			.andExpect(jsonPath("$.errors[0].code").value("REQUIRED"));
	}

	@Test
	void putChangesTime() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client(coach, "k@x.test", RelationshipStatus.ACTIVE);
		String id = book(coach, client.getId().toString(), library(coach, "W"), "2026-11-04");
		putTimed(coach, id, "07:05", 90).andExpect(status().isOk())
			.andExpect(jsonPath("$.startTime").value("07:05"))
			.andExpect(jsonPath("$.durationMinutes").value(90));
		send(coach, HttpMethod.GET, BASE + "/" + id, null).andExpect(jsonPath("$.startTime").value("07:05"));
	}

	@Test
	void putWithoutTimeClearsIt() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client(coach, "k@x.test", RelationshipStatus.ACTIVE);
		String id = bookTimedId(coach, client, "18:00", 60);
		putTimed(coach, id, null, null).andExpect(status().isOk())
			.andExpect(jsonPath("$.startTime").doesNotExist())
			.andExpect(jsonPath("$.durationMinutes").doesNotExist());
		send(coach, HttpMethod.GET, BASE + "/" + id, null).andExpect(jsonPath("$.startTime").doesNotExist())
			.andExpect(jsonPath("$.durationMinutes").doesNotExist());
	}

	private String bookTimedId(AppUser coach, AppUser client, String time, Integer duration) throws Exception {
		String response = bookTimed(coach, client.getId().toString(), library(coach, "W"), time, duration)
			.andExpect(status().isCreated()).andReturn().getResponse().getContentAsString();
		return JsonPath.read(response, "$.id");
	}

	@Test
	void untimedBookingStaysUntimed() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client(coach, "k@x.test", RelationshipStatus.ACTIVE);
		String id = book(coach, client.getId().toString(), library(coach, "W"), "2026-11-04");
		send(coach, HttpMethod.GET, BASE + "/" + id, null).andExpect(jsonPath("$.startTime").doesNotExist())
			.andExpect(jsonPath("$.durationMinutes").doesNotExist());
		putTimed(coach, id, null, null).andExpect(status().isOk()).andExpect(jsonPath("$.startTime").doesNotExist());
	}

	@Test
	void completedTimeIsImmutable() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client(coach, "k@x.test", RelationshipStatus.ACTIVE);
		String id = bookTimedId(coach, client, "18:00", 60);
		jdbc.update("UPDATE workout SET status = 'COMPLETED', started_at = now(), completed_at = now() WHERE id = ?", UUID.fromString(id));
		putTimed(coach, id, "09:00", 30).andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("WORKOUT_NOT_PLANNED"));
		send(coach, HttpMethod.GET, BASE + "/" + id, null).andExpect(jsonPath("$.startTime").value("18:00"))
			.andExpect(jsonPath("$.durationMinutes").value(60));
	}

	@Test
	void putPastMidnight() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client(coach, "k@x.test", RelationshipStatus.ACTIVE);
		String id = book(coach, client.getId().toString(), library(coach, "W"), "2026-11-04");
		putTimed(coach, id, "23:30", 60).andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("VALIDATION_FAILED"))
			.andExpect(jsonPath("$.errors[0].field").value("durationMinutes"))
			.andExpect(jsonPath("$.errors[0].code").value("OUT_OF_RANGE"));
	}

	@Test
	void deleteRemovesBooking() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client(coach, "k@x.test", RelationshipStatus.ACTIVE);
		String libraryId = library(coach, "W");
		String id = book(coach, client.getId().toString(), libraryId, "2026-11-04");
		send(coach, HttpMethod.DELETE, BASE + "/" + id, null).andExpect(status().isNoContent());
		send(coach, HttpMethod.GET, BASE + "/" + id, null).andExpect(status().isNotFound());
		send(coach, HttpMethod.GET, LIBRARY + "/" + libraryId, null).andExpect(status().isOk());
		assertEquals(0, jdbc.queryForObject("SELECT count(*) FROM workout WHERE id = ?", Integer.class, UUID.fromString(id)));
	}

	@Test
	void cannotBookAPlanCopy() throws Exception {
		AppUser coach = coach("coach@x.ro");
		AppUser client = client(coach, "client@x.ro", RelationshipStatus.ACTIVE);
		UUID plan = UUID.randomUUID();
		UUID copy = UUID.randomUUID();
		jdbc.update("INSERT INTO workout_plan (id, coach_id, name) VALUES (?, ?, 'Plan')", plan, coach.getId());
		jdbc.update("INSERT INTO workout (id, coach_id, name, workout_plan_id, day_index) VALUES (?, ?, 'Copy', ?, 0)",
				copy, coach.getId(), plan);

		bookRaw(coach, client.getId().toString(), copy.toString(), "2026-11-02").andExpect(status().isNotFound());
	}

	@Test
	void bookNotifiesClient() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client(coach, "k@x.test", RelationshipStatus.ACTIVE);

		String id = book(coach, client.getId().toString(), library(coach, "Push day"), "2026-11-04");

		assertThat(notifications.forUser(client.getId())).singleElement().satisfies(row -> {
			assertThat(row.get("type")).isEqualTo("WORKOUT_ASSIGNED");
			assertThat(row.get("related_user_id")).isEqualTo(coach.getId());
			assertThat(row.get("payload")).isEqualTo(
					Map.of("kind", "BOOKING", "workoutId", id, "workoutName", "Push day", "date", "2026-11-04"));
		});
		assertThat(notifications.forUser(coach.getId())).isEmpty();
	}

	@Test
	void editingOrDeletingBookingWritesNothing() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client(coach, "k@x.test", RelationshipStatus.ACTIVE);
		String id = book(coach, client.getId().toString(), library(coach, "Push day"), "2026-11-04");

		send(coach, HttpMethod.PUT, BASE + "/" + id,
				scheduled("2026-11-05", "Pull day", ex(BENCH, "null", set("WORKING", 5))))
			.andExpect(status().isOk());
		send(coach, HttpMethod.DELETE, BASE + "/" + id, null).andExpect(status().isNoContent());

		assertThat(notifications.forUser(client.getId())).hasSize(1);
		assertThat(notifications.forUser(coach.getId())).isEmpty();
	}

}
