package com.anafitlab.backend.workout;

import static com.anafitlab.backend.workout.ClientWorkoutLifecycleTest.expectCode;
import static com.anafitlab.backend.workout.ClientWorkoutLifecycleTest.expectField;
import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Instant;
import java.util.UUID;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

/** Rating a completed workout, at finish or later; once. */
class ClientWorkoutFeedbackTest extends ClientWorkoutFixtures {

	private static final String TICK = "{\"done\":true,\"actualReps\":10}";

	@BeforeEach
	void pair() {
		setUpPair();
	}

	@Test
	void rateLaterOnce() throws Exception {
		UUID id = finished(null);
		clock.set(Instant.parse("2026-01-16T08:00:00Z"));

		act(id, "feedback", "{\"rating\":5}").andExpect(status().isOk())
			.andExpect(jsonPath("$.status").value("COMPLETED"))
			.andExpect(jsonPath("$.rating").value(5));
		assertThat(jdbc.queryForObject("SELECT count(*) FROM feedback WHERE workout_id = ? AND client_id = ?"
				+ " AND coach_id = ? AND rating = 5 AND created_at = '2026-01-16T08:00:00Z'", Integer.class, id,
				client.getId(), coach.getId())).isEqualTo(1);

		expectCode(act(id, "feedback", "{\"rating\":2}"), 409, "ALREADY_RATED");

		UUID ratedAtFinish = finished(3);
		expectCode(act(ratedAtFinish, "feedback", "{\"rating\":4}"), 409, "ALREADY_RATED");
		assertThat(jdbc.queryForObject("SELECT rating FROM feedback WHERE workout_id = ?", Integer.class,
				ratedAtFinish)).isEqualTo(3);
		assertThat(jdbc.queryForObject("SELECT rating FROM feedback WHERE workout_id = ?", Integer.class, id))
			.isEqualTo(5);
	}

	@Test
	void rateNotOnSkippedOrInProgress() throws Exception {
		UUID skipped = workout(client, "Skipped", "2026-01-15", null);
		act(skipped, "skip", null).andExpect(status().isOk());
		UUID running = workout(client, "Running", "2026-01-15", null);
		act(running, "start", null).andExpect(status().isOk());
		UUID planned = workout(client, "Planned", "2026-01-15", null);

		expectCode(act(skipped, "feedback", "{\"rating\":4}"), 409, "WORKOUT_STATUS_CONFLICT");
		expectCode(act(running, "feedback", "{\"rating\":4}"), 409, "WORKOUT_STATUS_CONFLICT");
		expectCode(act(planned, "feedback", "{\"rating\":4}"), 409, "WORKOUT_STATUS_CONFLICT");
		assertThat(jdbc.queryForObject("SELECT count(*) FROM feedback", Integer.class)).isZero();
	}

	@Test
	void ratingRange() throws Exception {
		UUID id = finished(null);

		expectField(act(id, "feedback", "{\"rating\":0}"), "rating");
		expectField(act(id, "feedback", "{\"rating\":6}"), "rating");
		expectField(act(id, "feedback", "{}"), "rating");
		assertThat(jdbc.queryForObject("SELECT count(*) FROM feedback", Integer.class)).isZero();
		act(id, "feedback", "{\"rating\":1}").andExpect(status().isOk()).andExpect(jsonPath("$.rating").value(1));
	}

	/** A workout started, one set ticked and finished through the client endpoints. */
	private UUID finished(Integer rating) throws Exception {
		UUID id = workout(client, "Push " + UUID.randomUUID(), "2026-01-15", null);
		act(id, "start", null).andExpect(status().isOk());
		logSet(id, setIds(id).get(0), TICK).andExpect(status().isOk());
		act(id, "finish", rating == null ? null : "{\"rating\":" + rating + "}").andExpect(status().isOk());
		return id;
	}

}
