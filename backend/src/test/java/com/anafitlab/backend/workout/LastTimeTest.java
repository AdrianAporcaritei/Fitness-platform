package com.anafitlab.backend.workout;

import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;

import java.time.Instant;
import java.util.UUID;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.client.entity.RelationshipStatus;

/** The "last time" values on an exercise of the client's workout. */
class LastTimeTest extends ClientWorkoutFixtures {

	private static final String ME = "/api/v1/me/workouts/";

	@BeforeEach
	void pair() {
		setUpPair();
	}

	@Test
	void lastTimeFromLatestCompleted() throws Exception {
		UUID older = workout(client, "Older", "2026-01-02", null, "COMPLETED", Instant.parse("2026-01-02T10:00:00Z"), BENCH);
		tick(older, 1, 1, 5, "40", null);
		UUID latest = workout(client, "Latest", "2026-01-08", null, "COMPLETED", Instant.parse("2026-01-08T10:00:00Z"), BENCH, INCLINE);
		tick(latest, 1, 1, 8, "52.5", "8.5");
		tick(latest, 1, 2, 7, "50", null);
		UUID current = workout(client, "Current", "2026-01-15", null, "PLANNED", null, BENCH, INCLINE, "e0000000-0000-4000-8000-000000000003");

		getOk(client, ME + current)
			.andExpect(jsonPath("$.exercises[0].lastTime.date").value("2026-01-08"))
			.andExpect(jsonPath("$.exercises[0].lastTime.sets[*].reps", contains(8, 7)))
			.andExpect(jsonPath("$.exercises[0].lastTime.sets[0].weightKg").value(52.5))
			.andExpect(jsonPath("$.exercises[0].lastTime.sets[0].rpe").value(8.5))
			.andExpect(jsonPath("$.exercises[0].lastTime.sets[1].rpe").value(nullValue()))
			// Incline was completed in "latest" but no set ticked: no last time.
			.andExpect(jsonPath("$.exercises[1].lastTime").value(nullValue()))
			.andExpect(jsonPath("$.exercises[2].lastTime").value(nullValue()));
	}

	@Test
	void lastTimeIgnoresUntickedSkippedOtherClientsAndCurrent() throws Exception {
		AppUser other = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "o@x.test", "Other", "Client");
		fixtures.link(coach, other, RelationshipStatus.ACTIVE);
		// The one that counts.
		UUID good = workout(client, "Good", "2026-01-03", null, "COMPLETED", Instant.parse("2026-01-03T10:00:00Z"), BENCH);
		tick(good, 1, 1, 6, "45", null);
		// Newer but with no ticked set.
		workout(client, "Nothing ticked", "2026-01-05", null, "COMPLETED", Instant.parse("2026-01-05T10:00:00Z"), BENCH);
		// Newer, skipped (even with ticked values it is not COMPLETED).
		UUID skipped = workout(client, "Skipped", "2026-01-06", null, "SKIPPED", null, BENCH);
		jdbc.update("UPDATE workout_set s SET actual_reps = 99, completed_at = now() FROM workout_exercise we"
				+ " WHERE s.workout_exercise_id = we.id AND we.workout_id = ?", skipped);
		// Newer, another client's.
		UUID theirs = workout(other, "Theirs", "2026-01-07", null, "COMPLETED", Instant.parse("2026-01-07T10:00:00Z"), BENCH);
		tick(theirs, 1, 1, 12, "80", null);
		// Newest but it is the workout being read.
		UUID current = workout(client, "Current", "2026-01-09", null, "COMPLETED", Instant.parse("2026-01-09T10:00:00Z"), BENCH);
		tick(current, 1, 1, 11, "70", null);

		getOk(client, ME + current)
			.andExpect(jsonPath("$.exercises[0].lastTime.date").value("2026-01-03"))
			.andExpect(jsonPath("$.exercises[0].lastTime.sets.length()").value(1))
			.andExpect(jsonPath("$.exercises[0].lastTime.sets[0].reps").value(6));
	}

	@Test
	void noLastTimeWhenNeverDone() throws Exception {
		UUID current = workout(client, "Current", "2026-01-15", null);

		getOk(client, ME + current).andExpect(jsonPath("$.exercises[0].lastTime").value(nullValue()));
	}

}
