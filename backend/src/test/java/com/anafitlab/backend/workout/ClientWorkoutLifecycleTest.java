package com.anafitlab.backend.workout;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.atomic.AtomicInteger;
import java.util.concurrent.atomic.AtomicReference;

import javax.sql.DataSource;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpMethod;
import org.springframework.test.web.servlet.ResultActions;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.support.NotificationRows;
import com.anafitlab.backend.support.RowLockRace;
import com.jayway.jsonpath.JsonPath;

/** Start, cancel, skip and finish under /me/workouts/{id}. The test clock starts on 2026-01-15T10:00Z (UTC). */
class ClientWorkoutLifecycleTest extends ClientWorkoutFixtures {

	private static final String ME = "/api/v1/me/workouts/";

	private static final String COACH_BOOKINGS = "/api/v1/coach/scheduled-workouts/";

	private static final String TICK = "{\"done\":true,\"actualReps\":10,\"actualWeightKg\":50}";

	@Autowired
	NotificationRows notifications;

	@Autowired
	DataSource dataSource;

	@BeforeEach
	void pair() {
		setUpPair();
	}

	@Test
	void startSetsInProgressAndStartedAt() throws Exception {
		UUID id = workout(client, "Push", "2026-01-15", null);

		act(id, "start", null).andExpect(status().isOk())
			.andExpect(jsonPath("$.id").value(id.toString()))
			.andExpect(jsonPath("$.status").value("IN_PROGRESS"))
			.andExpect(jsonPath("$.startedAt").value("2026-01-15T10:00:00Z"))
			.andExpect(jsonPath("$.canAct").value(true))
			.andExpect(jsonPath("$.exercises[0].sets[0].done").value(false));

		assertThat(jdbc.queryForObject("SELECT status FROM workout WHERE id = ?", String.class, id))
			.isEqualTo("IN_PROGRESS");
		assertThat(jdbc.queryForObject("SELECT started_at FROM workout WHERE id = ?", java.sql.Timestamp.class, id)
			.toInstant()).isEqualTo(Instant.parse("2026-01-15T10:00:00Z"));
	}

	@Test
	void startFutureWorkoutConflicts() throws Exception {
		UUID tomorrow = workout(client, "Tomorrow", "2026-01-16", null);
		UUID missed = workout(client, "Missed", "2026-01-10", null);

		expectCode(act(tomorrow, "start", null), 409, "WORKOUT_NOT_STARTED_YET");
		assertThat(statusOf(tomorrow)).isEqualTo("PLANNED");
		// A missed workout can still be done now.
		act(missed, "start", null).andExpect(status().isOk()).andExpect(jsonPath("$.status").value("IN_PROGRESS"));
	}

	@Test
	void startUsesClientTimezone() throws Exception {
		clock.set(Instant.parse("2026-11-16T22:30:00Z"));
		UUID seventeenth = workout(client, "Seventeenth", "2026-11-17", null);

		jdbc.update("UPDATE app_user SET timezone = 'UTC' WHERE id = ?", client.getId());
		expectCode(act(seventeenth, "start", null), 409, "WORKOUT_NOT_STARTED_YET");

		jdbc.update("UPDATE app_user SET timezone = 'Europe/Bucharest' WHERE id = ?", client.getId());
		act(seventeenth, "start", null).andExpect(status().isOk())
			.andExpect(jsonPath("$.status").value("IN_PROGRESS"))
			.andExpect(jsonPath("$.startedAt").value("2026-11-16T22:30:00Z"));
	}

	@Test
	void secondStartConflicts() throws Exception {
		UUID first = workout(client, "First", "2026-01-15", null);
		UUID second = workout(client, "Second", "2026-01-15", null);

		act(first, "start", null).andExpect(status().isOk());
		expectCode(act(second, "start", null), 409, "ANOTHER_WORKOUT_IN_PROGRESS");
		assertThat(statusOf(second)).isEqualTo("PLANNED");
	}

	@Test
	void startReturnsCurrentSetIds() throws Exception {
		UUID id = workout(client, "Push", "2026-01-15", null);
		List<UUID> previewIds = setIds(id);
		getOk(client, ME + id).andExpect(jsonPath("$.exercises[0].sets[0].id").value(previewIds.get(0).toString()));

		// The coach saves new content while the client looks at the preview: set rows are recreated.
		String set = "{\"setType\":\"WORKING\",\"reps\":5}";
		send(coach, HttpMethod.PUT, COACH_BOOKINGS + id, "{\"name\":\"Push\",\"scheduledDate\":\"2026-01-15\","
				+ "\"exercises\":[{\"exerciseId\":\"" + BENCH + "\",\"sets\":[" + set + "," + set + "," + set + "]}]}")
			.andExpect(status().isOk());

		String body = act(id, "start", null).andExpect(status().isOk()).andReturn().getResponse()
			.getContentAsString();
		List<String> startedIds = JsonPath.read(body, "$.exercises[0].sets[*].id");
		List<UUID> started = startedIds.stream().map(UUID::fromString).toList();

		assertThat(started).containsExactlyElementsOf(setIds(id)).hasSize(3).doesNotContainAnyElementsOf(previewIds);
		logSet(id, started.get(0), TICK).andExpect(status().isOk());
	}

	@Test
	void cancelOnlyWithoutTickedSets() throws Exception {
		UUID id = workout(client, "Push", "2026-01-15", null);
		act(id, "start", null).andExpect(status().isOk());
		UUID set = setIds(id).get(0);
		logSet(id, set, TICK).andExpect(status().isOk());

		expectCode(act(id, "cancel", null), 409, "SETS_LOGGED");
		assertThat(statusOf(id)).isEqualTo("IN_PROGRESS");

		logSet(id, set, "{\"done\":false}").andExpect(status().isOk());
		act(id, "cancel", null).andExpect(status().isOk())
			.andExpect(jsonPath("$.status").value("PLANNED"))
			.andExpect(jsonPath("$.startedAt").value(nullValue()));
		assertThat(jdbc.queryForObject("SELECT started_at IS NULL FROM workout WHERE id = ?", Boolean.class, id))
			.isTrue();
		// Planned again: it can be started again.
		act(id, "start", null).andExpect(status().isOk());
	}

	@Test
	void skipStoresReasonAndIsFinal() throws Exception {
		UUID id = workout(client, "Push", "2026-01-15", null);

		act(id, "skip", "{\"reason\":\"Sick today\"}").andExpect(status().isOk())
			.andExpect(jsonPath("$.status").value("SKIPPED"))
			.andExpect(jsonPath("$.clientNotes").value("Sick today"))
			.andExpect(jsonPath("$.startedAt").value(nullValue()));
		assertThat(jdbc.queryForObject("SELECT client_notes FROM workout WHERE id = ?", String.class, id))
			.isEqualTo("Sick today");

		for (String action : new String[] { "start", "skip", "cancel", "finish" }) {
			expectCode(act(id, action, null), 409, "WORKOUT_STATUS_CONFLICT");
		}
		expectCode(act(id, "feedback", "{\"rating\":4}"), 409, "WORKOUT_STATUS_CONFLICT");
		expectCode(logSet(id, setIds(id).get(0), TICK), 409, "WORKOUT_STATUS_CONFLICT");
		expectCode(send(coach, HttpMethod.PUT, COACH_BOOKINGS + id, "{\"name\":\"Changed\",\"scheduledDate\":"
				+ "\"2026-01-16\",\"exercises\":[{\"exerciseId\":\"" + BENCH + "\",\"sets\":[{\"setType\":\"WORKING\","
				+ "\"reps\":5}]}]}"), 409, "WORKOUT_NOT_PLANNED");
		assertThat(statusOf(id)).isEqualTo("SKIPPED");

		// Without a body (and a missed workout): no reason.
		UUID missed = workout(client, "Missed", "2026-01-12", null);
		act(missed, "skip", null).andExpect(status().isOk())
			.andExpect(jsonPath("$.status").value("SKIPPED"))
			.andExpect(jsonPath("$.clientNotes").value(nullValue()));

		UUID other = workout(client, "Other", "2026-01-15", null);
		expectField(act(other, "skip", "{\"reason\":\"" + "x".repeat(2001) + "\"}"), "reason");
	}

	@Test
	void skipFutureConflicts() throws Exception {
		UUID id = workout(client, "Tomorrow", "2026-01-16", null);

		expectCode(act(id, "skip", "{\"reason\":\"Away\"}"), 409, "WORKOUT_NOT_STARTED_YET");
		assertThat(statusOf(id)).isEqualTo("PLANNED");
	}

	@Test
	void finishNeedsTickedSet() throws Exception {
		UUID id = workout(client, "Push", "2026-01-15", null);
		act(id, "start", null).andExpect(status().isOk());

		expectCode(act(id, "finish", "{\"perceivedExertion\":5}"), 409, "NO_SETS_LOGGED");
		assertThat(statusOf(id)).isEqualTo("IN_PROGRESS");
	}

	@Test
	void finishStoresEffortCommentRating() throws Exception {
		UUID id = workout(client, "Push", "2026-01-15", null);
		act(id, "start", null).andExpect(status().isOk());
		logSet(id, setIds(id).get(0), TICK).andExpect(status().isOk());
		clock.set(Instant.parse("2026-01-15T11:05:00Z"));

		expectField(act(id, "finish", "{\"perceivedExertion\":11}"), "perceivedExertion");
		expectField(act(id, "finish", "{\"perceivedExertion\":0}"), "perceivedExertion");
		expectField(act(id, "finish", "{\"rating\":6}"), "rating");
		expectField(act(id, "finish", "{\"comment\":\"" + "x".repeat(2001) + "\"}"), "comment");
		assertThat(statusOf(id)).isEqualTo("IN_PROGRESS");

		act(id, "finish", "{\"perceivedExertion\":7,\"rating\":4,\"comment\":\"Felt strong\"}")
			.andExpect(status().isOk())
			.andExpect(jsonPath("$.status").value("COMPLETED"))
			.andExpect(jsonPath("$.completedAt").value("2026-01-15T11:05:00Z"))
			.andExpect(jsonPath("$.startedAt").value("2026-01-15T10:00:00Z"))
			.andExpect(jsonPath("$.perceivedExertion").value(7))
			.andExpect(jsonPath("$.clientNotes").value("Felt strong"))
			.andExpect(jsonPath("$.rating").value(4))
			.andExpect(jsonPath("$.doneSetCount").value(1));

		assertThat(jdbc.queryForObject("SELECT perceived_exertion FROM workout WHERE id = ?", Integer.class, id))
			.isEqualTo(7);
		assertThat(jdbc.queryForObject("SELECT count(*) FROM feedback WHERE workout_id = ? AND client_id = ?"
				+ " AND coach_id = ? AND rating = 4 AND created_at = '2026-01-15T11:05:00Z'", Integer.class, id,
				client.getId(), coach.getId())).isEqualTo(1);

		// Finishing without anything optional leaves no rating.
		UUID bare = workout(client, "Bare", "2026-01-15", null);
		act(bare, "start", null).andExpect(status().isOk());
		logSet(bare, setIds(bare).get(1), TICK).andExpect(status().isOk());
		act(bare, "finish", null).andExpect(status().isOk())
			.andExpect(jsonPath("$.status").value("COMPLETED"))
			.andExpect(jsonPath("$.perceivedExertion").value(nullValue()))
			.andExpect(jsonPath("$.rating").value(nullValue()));
		assertThat(jdbc.queryForObject("SELECT count(*) FROM feedback WHERE workout_id = ?", Integer.class, bare))
			.isZero();
	}

	@Test
	void finishedWorkoutIsImmutable() throws Exception {
		UUID id = workout(client, "Push", "2026-01-15", null);
		act(id, "start", null).andExpect(status().isOk());
		UUID set = setIds(id).get(0);
		logSet(id, set, TICK).andExpect(status().isOk());
		act(id, "finish", null).andExpect(status().isOk());

		for (String action : new String[] { "start", "skip", "cancel", "finish" }) {
			expectCode(act(id, action, null), 409, "WORKOUT_STATUS_CONFLICT");
		}
		expectCode(logSet(id, set, "{\"done\":false}"), 409, "WORKOUT_STATUS_CONFLICT");
		expectCode(logSet(id, setIds(id).get(1), TICK), 409, "WORKOUT_STATUS_CONFLICT");
		expectCode(send(coach, HttpMethod.PUT, COACH_BOOKINGS + id, "{\"name\":\"Changed\",\"scheduledDate\":"
				+ "\"2026-01-15\",\"exercises\":[{\"exerciseId\":\"" + BENCH + "\",\"sets\":[{\"setType\":\"WORKING\","
				+ "\"reps\":5}]}]}"), 409, "WORKOUT_NOT_PLANNED");
		expectCode(send(coach, HttpMethod.DELETE, COACH_BOOKINGS + id, null), 409, "WORKOUT_NOT_PLANNED");

		assertThat(statusOf(id)).isEqualTo("COMPLETED");
		assertThat(jdbc.queryForObject("SELECT count(*) FROM workout_set WHERE id = ? AND completed_at IS NOT NULL"
				+ " AND actual_reps = 10", Integer.class, set)).isEqualTo(1);
		// Rating is the one thing still allowed, while unrated.
		act(id, "feedback", "{\"rating\":5}").andExpect(status().isOk()).andExpect(jsonPath("$.rating").value(5));
	}

	@Test
	void pausedOrEndedCannotAct() throws Exception {
		UUID planned = workout(client, "Planned", "2026-01-15", null);
		UUID running = workout(client, "Running", "2026-01-15", null, "IN_PROGRESS",
				Instant.parse("2026-01-15T09:00:00Z"), BENCH);
		tick(running, 1, 1, 10, "50", null);
		UUID done = workout(client, "Done", "2026-01-14", null, "COMPLETED", Instant.parse("2026-01-14T10:00:00Z"),
				BENCH);
		tick(done, 1, 1, 10, "50", null);

		for (RelationshipStatus relationship : new RelationshipStatus[] { RelationshipStatus.PAUSED,
				RelationshipStatus.ENDED }) {
			jdbc.update("UPDATE coach_client SET status = ? WHERE client_id = ?", relationship.name(),
					client.getId());
			expectAllBlocked(planned, running, done);
		}

		// The client now has another coach: the old coach's workouts are not actionable either.
		AppUser other = fixtures.user(Role.COACH, UserStatus.ACTIVE, "c2@x.test");
		fixtures.link(other, client, RelationshipStatus.ACTIVE);
		expectAllBlocked(planned, running, done);

		assertThat(statusOf(planned)).isEqualTo("PLANNED");
		assertThat(statusOf(running)).isEqualTo("IN_PROGRESS");
		assertThat(jdbc.queryForObject("SELECT count(*) FROM feedback", Integer.class)).isZero();
	}

	private void expectAllBlocked(UUID planned, UUID running, UUID done) throws Exception {
		expectCode(act(planned, "start", null), 409, "RELATIONSHIP_NOT_ACTIVE");
		expectCode(act(planned, "skip", null), 409, "RELATIONSHIP_NOT_ACTIVE");
		expectCode(act(running, "cancel", null), 409, "RELATIONSHIP_NOT_ACTIVE");
		expectCode(act(running, "finish", null), 409, "RELATIONSHIP_NOT_ACTIVE");
		expectCode(logSet(running, setIds(running).get(1), TICK), 409, "RELATIONSHIP_NOT_ACTIVE");
		expectCode(act(done, "feedback", "{\"rating\":3}"), 409, "RELATIONSHIP_NOT_ACTIVE");
	}

	@Test
	void pausedMidWorkoutBlocksThenResumes() throws Exception {
		UUID id = workout(client, "Push", "2026-01-15", null);
		act(id, "start", null).andExpect(status().isOk());
		List<UUID> sets = setIds(id);
		logSet(id, sets.get(0), TICK).andExpect(status().isOk());

		relationship(RelationshipStatus.PAUSED);
		expectCode(logSet(id, sets.get(1), TICK), 409, "RELATIONSHIP_NOT_ACTIVE");
		expectCode(logSet(id, sets.get(0), "{\"done\":false}"), 409, "RELATIONSHIP_NOT_ACTIVE");
		expectCode(act(id, "finish", null), 409, "RELATIONSHIP_NOT_ACTIVE");
		expectCode(act(id, "cancel", null), 409, "RELATIONSHIP_NOT_ACTIVE");
		getOk(client, ME + id)
			.andExpect(jsonPath("$.canAct").value(false))
			.andExpect(jsonPath("$.status").value("IN_PROGRESS"))
			.andExpect(jsonPath("$.doneSetCount").value(1));

		relationship(RelationshipStatus.ACTIVE);
		logSet(id, sets.get(1), TICK).andExpect(status().isOk());
		getOk(client, ME + id)
			.andExpect(jsonPath("$.canAct").value(true))
			.andExpect(jsonPath("$.doneSetCount").value(2))
			.andExpect(jsonPath("$.exercises[0].sets[*].done", contains(true, true)));
		act(id, "finish", null).andExpect(status().isOk()).andExpect(jsonPath("$.status").value("COMPLETED"));
	}

	@Test
	void previousCoachInProgressDoesNotBlock() throws Exception {
		UUID old = workout(client, "Old coach", "2026-01-15", null);
		act(old, "start", null).andExpect(status().isOk());
		AppUser next = switchCoach();
		UUID current = workoutOf(next, "New coach", "2026-01-15");

		act(current, "start", null).andExpect(status().isOk()).andExpect(jsonPath("$.status").value("IN_PROGRESS"));
		getOk(client, ME + old)
			.andExpect(jsonPath("$.status").value("IN_PROGRESS"))
			.andExpect(jsonPath("$.canAct").value(false));
		expectCode(act(old, "finish", null), 409, "RELATIONSHIP_NOT_ACTIVE");
		// The new coach's in-progress workout still counts for the one-at-a-time rule.
		UUID second = workoutOf(next, "Second", "2026-01-15");
		expectCode(act(second, "start", null), 409, "ANOTHER_WORKOUT_IN_PROGRESS");
	}

	@Test
	void coachDeleteWaitsForClientStart() throws Exception {
		UUID id = workout(client, "Push", "2026-01-15", null);
		AtomicInteger coachStatus = new AtomicInteger();
		AtomicReference<String> coachBody = new AtomicReference<>();

		Throwable outcome = RowLockRace.run(dataSource, "SELECT 1 FROM workout WHERE id = ? FOR UPDATE",
				"UPDATE workout SET status = 'IN_PROGRESS', started_at = now() WHERE id = ?", id, () -> {
					try {
						var response = send(coach, HttpMethod.DELETE, COACH_BOOKINGS + id, null).andReturn()
							.getResponse();
						coachStatus.set(response.getStatus());
						coachBody.set(response.getContentAsString());
					}
					catch (Exception e) {
						throw new IllegalStateException(e);
					}
				});

		assertThat(outcome).isNull();
		assertThat(coachStatus.get()).isEqualTo(409);
		assertThat(coachBody.get()).contains("WORKOUT_NOT_PLANNED");
		assertThat(statusOf(id)).isEqualTo("IN_PROGRESS");
		assertThat(setIds(id)).hasSize(2);
	}

	@Test
	void parallelStartsLetOnlyOneThrough() throws Exception {
		UUID first = workout(client, "First", "2026-01-15", null);
		UUID second = workout(client, "Second", "2026-01-15", null);
		List<AtomicInteger> statuses = List.of(new AtomicInteger(), new AtomicInteger());
		List<AtomicReference<String>> bodies = List.of(new AtomicReference<>(), new AtomicReference<>());
		List<UUID> ids = List.of(first, second);
		Runnable[] starts = new Runnable[2];
		for (int i = 0; i < 2; i++) {
			int n = i;
			starts[i] = () -> {
				try {
					var response = act(ids.get(n), "start", null).andReturn().getResponse();
					statuses.get(n).set(response.getStatus());
					bodies.get(n).set(response.getContentAsString());
				}
				catch (Exception e) {
					throw new IllegalStateException(e);
				}
			};
		}

		// Both starts queue up behind the client's relationship row, then run at the same time.
		List<Throwable> outcomes = RowLockRace.runAll(dataSource,
				"SELECT 1 FROM coach_client WHERE client_id = ? FOR UPDATE", client.getId(), starts);

		assertThat(outcomes).containsOnlyNulls();
		assertThat(List.of(statuses.get(0).get(), statuses.get(1).get())).containsExactlyInAnyOrder(200, 409);
		int loser = statuses.get(0).get() == 409 ? 0 : 1;
		assertThat(bodies.get(loser).get()).contains("ANOTHER_WORKOUT_IN_PROGRESS");
		assertThat(statusOf(ids.get(loser))).isEqualTo("PLANNED");
		assertThat(statusOf(ids.get(1 - loser))).isEqualTo("IN_PROGRESS");
	}

	private void relationship(RelationshipStatus target) throws Exception {
		send(coach, HttpMethod.PATCH, "/api/v1/coach/clients/" + client.getId() + "/relationship",
				"{\"status\":\"" + target.name() + "\"}").andExpect(status().isOk());
	}

	private String statusOf(UUID id) {
		return jdbc.queryForObject("SELECT status FROM workout WHERE id = ?", String.class, id);
	}

	static void expectCode(ResultActions result, int httpStatus, String code) throws Exception {
		result.andExpect(status().is(httpStatus)).andExpect(jsonPath("$.code").value(code));
	}

	static void expectField(ResultActions result, String field) throws Exception {
		result.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("VALIDATION_FAILED"))
			.andExpect(jsonPath("$.errors[0].field").value(field));
	}

	@Test
	void finishNotifiesCoach() throws Exception {
		UUID id = loggedWorkout("Push");

		act(id, "finish", "{\"rating\":4}").andExpect(status().isOk());

		assertOnlyCoachNotified("WORKOUT_COMPLETED",
				Map.of("workoutId", id.toString(), "workoutName", "Push", "stars", 4));
	}

	@Test
	void finishWithoutRatingOmitsStars() throws Exception {
		UUID id = loggedWorkout("Push");

		act(id, "finish", null).andExpect(status().isOk());

		assertOnlyCoachNotified("WORKOUT_COMPLETED", Map.of("workoutId", id.toString(), "workoutName", "Push"));
	}

	@Test
	void skipNotifiesCoach() throws Exception {
		UUID id = workout(client, "Legs", "2026-01-15", null);

		act(id, "skip", "{\"reason\":\"Sick\"}").andExpect(status().isOk());

		assertOnlyCoachNotified("WORKOUT_SKIPPED", Map.of("workoutId", id.toString(), "workoutName", "Legs"));
	}

	@Test
	void finishWithoutSetsWritesNothing() throws Exception {
		UUID id = workout(client, "Push", "2026-01-15", null);
		act(id, "start", null).andExpect(status().isOk());

		expectCode(act(id, "finish", null), 409, "NO_SETS_LOGGED");

		assertThat(notifications.forUser(coach.getId())).isEmpty();
	}

	@Test
	void rateWritesNothing() throws Exception {
		UUID id = loggedWorkout("Push");
		act(id, "finish", null).andExpect(status().isOk());

		act(id, "feedback", "{\"rating\":5}").andExpect(status().isOk());

		assertThat(notifications.forUser(coach.getId())).hasSize(1);
		assertThat(notifications.forUser(client.getId())).isEmpty();
	}

	/** An IN_PROGRESS workout of today with one set ticked, ready to finish. */
	private UUID loggedWorkout(String name) throws Exception {
		UUID id = workout(client, name, "2026-01-15", null);
		act(id, "start", null).andExpect(status().isOk());
		logSet(id, setIds(id).get(0), TICK).andExpect(status().isOk());
		return id;
	}

	private void assertOnlyCoachNotified(String type, Map<String, Object> payload) {
		assertThat(notifications.forUser(coach.getId())).singleElement().satisfies(row -> {
			assertThat(row.get("type")).isEqualTo(type);
			assertThat(row.get("related_user_id")).isEqualTo(client.getId());
			assertThat(row.get("payload")).isEqualTo(payload);
			assertThat(row.get("read_at")).isNull();
		});
		assertThat(notifications.forUser(client.getId())).isEmpty();
	}

}
