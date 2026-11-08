package com.anafitlab.backend.workout;

import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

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
import com.anafitlab.backend.support.MutableClock;
import com.anafitlab.backend.support.TestFixtures;

/** A coach with an ACTIVE client, and SQL helpers that put dated workouts into any state. */
abstract class ClientWorkoutFixtures extends IntegrationTestBase {

	static final String BENCH = "e0000000-0000-4000-8000-000000000001";

	static final String INCLINE = "e0000000-0000-4000-8000-000000000002";

	@Autowired
	MockMvc mockMvc;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	MutableClock clock;

	@Autowired
	JdbcTemplate jdbc;

	AppUser coach;

	AppUser client;

	void setUpPair() {
		coach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "c@x.test");
		client = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "k@x.test", "Ana", "Pop");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
	}

	ResultActions get(AppUser actor, String path) throws Exception {
		return mockMvc.perform(MockMvcRequestBuilders.get(path).header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor)));
	}

	ResultActions getOk(AppUser actor, String path) throws Exception {
		return get(actor, path).andExpect(status().isOk());
	}

	/** Ends the client's link with {@code coach} and links them ACTIVE to a new coach, returned. */
	AppUser switchCoach() {
		jdbc.update("UPDATE coach_client SET status = 'ENDED' WHERE client_id = ?", client.getId());
		AppUser next = fixtures.user(Role.COACH, UserStatus.ACTIVE, "next@x.test");
		fixtures.link(next, client, RelationshipStatus.ACTIVE);
		return next;
	}

	/** A dated PLANNED workout of the client from the given coach (BENCH, two sets). */
	UUID workoutOf(AppUser from, String name, String date) {
		UUID id = workout(client, name, date, null);
		jdbc.update("UPDATE workout SET coach_id = ? WHERE id = ?", from.getId(), id);
		return id;
	}

	/** Any request as the actor; json may be null (no body). */
	ResultActions send(AppUser actor, HttpMethod method, String path, String json) throws Exception {
		MockHttpServletRequestBuilder request = MockMvcRequestBuilders.request(method, path)
			.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor));
		if (json != null) {
			request.contentType(MediaType.APPLICATION_JSON).content(json);
		}
		return mockMvc.perform(request);
	}

	/** POST /me/workouts/{id}/{action} as the client. */
	ResultActions act(UUID id, String action, String json) throws Exception {
		return send(client, HttpMethod.POST, "/api/v1/me/workouts/" + id + "/" + action, json);
	}

	/** PUT /me/workouts/{id}/sets/{setId} as the client. */
	ResultActions logSet(UUID id, UUID setId, String json) throws Exception {
		return send(client, HttpMethod.PUT, "/api/v1/me/workouts/" + id + "/sets/" + setId, json);
	}

	/** The workout's set ids, by exercise position then set number. */
	List<UUID> setIds(UUID workoutId) {
		return jdbc.queryForList("SELECT s.id FROM workout_set s JOIN workout_exercise we ON we.id = s.workout_exercise_id"
				+ " WHERE we.workout_id = ? ORDER BY we.position, s.set_number", UUID.class, workoutId);
	}

	/** A dated PLANNED workout of the client with one exercise (BENCH) of two sets. */
	UUID workout(AppUser owner, String name, String date, String time) {
		return workout(owner, name, date, time, "PLANNED", null, BENCH);
	}

	/**
	 * A dated workout in the given status; one exercise per id, two sets each. COMPLETED gets
	 * {@code completedAt} (and started_at one hour earlier); IN_PROGRESS gets started_at = completedAt.
	 */
	UUID workout(AppUser owner, String name, String date, String time, String status, Instant completedAt,
			String... exerciseIds) {
		UUID id = UUID.randomUUID();
		Instant at = completedAt == null ? Instant.parse("2026-01-10T10:00:00Z") : completedAt;
		boolean completed = status.equals("COMPLETED");
		boolean started = completed || status.equals("IN_PROGRESS");
		jdbc.update("INSERT INTO workout (id, coach_id, name, client_id, scheduled_date, start_time, duration_minutes,"
				+ " status, created_at, updated_at, started_at, completed_at)"
				+ " VALUES (?, ?, ?, ?, ?::date, ?::time, ?, ?, now(), ?, ?, ?)", id, coach.getId(), name,
				owner.getId(), date, time, time == null ? null : 60, status, java.sql.Timestamp.from(at),
				started ? java.sql.Timestamp.from(completed ? at.minusSeconds(3600) : at) : null,
				completed ? java.sql.Timestamp.from(at) : null);
		int position = 1;
		for (String exerciseId : exerciseIds) {
			UUID weId = UUID.randomUUID();
			jdbc.update("INSERT INTO workout_exercise (id, workout_id, exercise_id, position) VALUES (?, ?, ?::uuid, ?)",
					weId, id, exerciseId, position++);
			for (int n = 1; n <= 2; n++) {
				jdbc.update("INSERT INTO workout_set (id, workout_exercise_id, set_number, set_type, planned_reps,"
						+ " planned_weight_kg) VALUES (gen_random_uuid(), ?, ?, 'WORKING', 10, 50)", weId, n);
			}
		}
		return id;
	}

	/** Ticks the set (1-based) of the workout's exercise at the position (1-based). */
	void tick(UUID workoutId, int position, int setNumber, int reps, String weight, String rpe) {
		jdbc.update("UPDATE workout_set s SET actual_reps = ?, actual_weight_kg = ?::numeric, actual_rpe = ?::numeric,"
				+ " completed_at = now() FROM workout_exercise we WHERE s.workout_exercise_id = we.id"
				+ " AND we.workout_id = ? AND we.position = ? AND s.set_number = ?", reps, weight, rpe, workoutId,
				position, setNumber);
	}

	void tickAll(UUID workoutId) {
		jdbc.update("UPDATE workout_set s SET actual_reps = 10, actual_weight_kg = 50, completed_at = now()"
				+ " FROM workout_exercise we WHERE s.workout_exercise_id = we.id AND we.workout_id = ?", workoutId);
	}

}
