package com.anafitlab.backend.workout;

import static com.anafitlab.backend.workout.ClientWorkoutLifecycleTest.expectCode;
import static com.anafitlab.backend.workout.ClientWorkoutLifecycleTest.expectField;
import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

/** Ticking, editing and unticking sets of an IN_PROGRESS workout. The test clock starts on 2026-01-15T10:00Z. */
class ClientWorkoutLoggingTest extends ClientWorkoutFixtures {

	private UUID id;

	private List<UUID> sets;

	@BeforeEach
	void startWorkout() throws Exception {
		setUpPair();
		id = workout(client, "Push", "2026-01-15", null);
		act(id, "start", null).andExpect(status().isOk());
		sets = setIds(id);
	}

	@Test
	void tickStoresValuesAndCompletedAt() throws Exception {
		clock.set(Instant.parse("2026-01-15T10:07:00Z"));

		logSet(id, sets.get(0), "{\"done\":true,\"actualReps\":8,\"actualWeightKg\":52.5,\"actualRpe\":8.5}")
			.andExpect(status().isOk())
			.andExpect(jsonPath("$.id").value(sets.get(0).toString()))
			.andExpect(jsonPath("$.done").value(true))
			.andExpect(jsonPath("$.setNumber").value(1))
			.andExpect(jsonPath("$.plannedReps").value(10))
			.andExpect(jsonPath("$.actualReps").value(8))
			.andExpect(jsonPath("$.actualWeightKg").value(52.5))
			.andExpect(jsonPath("$.actualRpe").value(8.5))
			.andExpect(jsonPath("$.completedAt").value("2026-01-15T10:07:00Z"));

		Map<String, Object> row = jdbc.queryForMap("SELECT actual_reps, actual_weight_kg::text AS kg,"
				+ " actual_rpe::text AS rpe, completed_at FROM workout_set WHERE id = ?", sets.get(0));
		assertThat(row.get("actual_reps")).isEqualTo(8);
		assertThat(row.get("kg")).isEqualTo("52.50");
		assertThat(row.get("rpe")).isEqualTo("8.5");
		assertThat(((java.sql.Timestamp) row.get("completed_at")).toInstant())
			.isEqualTo(Instant.parse("2026-01-15T10:07:00Z"));
		getOk(client, "/api/v1/me/workouts/" + id).andExpect(jsonPath("$.doneSetCount").value(1));

		// Weight and RPE are optional; zero reps and zero kg are allowed.
		logSet(id, sets.get(1), "{\"done\":true,\"actualReps\":0,\"actualWeightKg\":0}").andExpect(status().isOk())
			.andExpect(jsonPath("$.actualReps").value(0))
			.andExpect(jsonPath("$.actualRpe").value(nullValue()));
	}

	@Test
	void retickKeepsCompletedAt() throws Exception {
		logSet(id, sets.get(0), "{\"done\":true,\"actualReps\":8,\"actualWeightKg\":50}").andExpect(status().isOk());
		clock.set(Instant.parse("2026-01-15T10:20:00Z"));

		logSet(id, sets.get(0), "{\"done\":true,\"actualReps\":9,\"actualWeightKg\":55}").andExpect(status().isOk())
			.andExpect(jsonPath("$.actualReps").value(9))
			.andExpect(jsonPath("$.actualWeightKg").value(55))
			.andExpect(jsonPath("$.completedAt").value("2026-01-15T10:00:00Z"));
	}

	@Test
	void untickClearsValues() throws Exception {
		logSet(id, sets.get(0), "{\"done\":true,\"actualReps\":8,\"actualWeightKg\":50,\"actualRpe\":7}")
			.andExpect(status().isOk());

		logSet(id, sets.get(0), "{\"done\":false,\"actualReps\":8,\"actualWeightKg\":50}").andExpect(status().isOk())
			.andExpect(jsonPath("$.done").value(false))
			.andExpect(jsonPath("$.actualReps").value(nullValue()))
			.andExpect(jsonPath("$.actualWeightKg").value(nullValue()))
			.andExpect(jsonPath("$.actualRpe").value(nullValue()))
			.andExpect(jsonPath("$.completedAt").value(nullValue()));
		assertThat(jdbc.queryForObject("SELECT actual_reps IS NULL AND actual_weight_kg IS NULL AND actual_rpe IS NULL"
				+ " AND completed_at IS NULL FROM workout_set WHERE id = ?", Boolean.class, sets.get(0))).isTrue();
	}

	@Test
	void tickNeedsActualReps() throws Exception {
		expectField(logSet(id, sets.get(0), "{\"done\":true,\"actualWeightKg\":50}"), "actualReps");
		expectField(logSet(id, sets.get(0), "{\"actualReps\":5}"), "done");
		assertThat(jdbc.queryForObject("SELECT completed_at IS NULL FROM workout_set WHERE id = ?", Boolean.class,
				sets.get(0))).isTrue();
	}

	@Test
	void rangesValidated() throws Exception {
		expectField(logSet(id, sets.get(0), "{\"done\":true,\"actualReps\":101}"), "actualReps");
		expectField(logSet(id, sets.get(0), "{\"done\":true,\"actualReps\":-1}"), "actualReps");
		expectField(logSet(id, sets.get(0), "{\"done\":true,\"actualReps\":5,\"actualWeightKg\":1000.01}"),
				"actualWeightKg");
		expectField(logSet(id, sets.get(0), "{\"done\":true,\"actualReps\":5,\"actualWeightKg\":-0.5}"),
				"actualWeightKg");
		expectField(logSet(id, sets.get(0), "{\"done\":true,\"actualReps\":5,\"actualRpe\":7.3}"), "actualRpe");
		expectField(logSet(id, sets.get(0), "{\"done\":true,\"actualReps\":5,\"actualRpe\":0.5}"), "actualRpe");
		expectField(logSet(id, sets.get(0), "{\"done\":true,\"actualReps\":5,\"actualRpe\":10.5}"), "actualRpe");
		logSet(id, sets.get(0), "{\"done\":true,\"actualReps\":100,\"actualWeightKg\":1000,\"actualRpe\":10}")
			.andExpect(status().isOk());
	}

	@Test
	void setOfAnotherWorkout404() throws Exception {
		UUID other = workout(client, "Other", "2026-01-15", null);

		expectCode(logSet(id, setIds(other).get(0), "{\"done\":true,\"actualReps\":5}"), 404,
				"WORKOUT_SET_NOT_FOUND");
		expectCode(logSet(id, UUID.randomUUID(), "{\"done\":true,\"actualReps\":5}"), 404, "WORKOUT_SET_NOT_FOUND");
		expectCode(logSet(UUID.randomUUID(), sets.get(0), "{\"done\":true,\"actualReps\":5}"), 404,
				"WORKOUT_NOT_FOUND");
		assertThat(jdbc.queryForObject("SELECT count(*) FROM workout_set WHERE completed_at IS NOT NULL",
				Integer.class)).isZero();
	}

	@Test
	void logOutsideInProgressConflicts() throws Exception {
		UUID planned = workout(client, "Planned", "2026-01-15", null);
		expectCode(logSet(planned, setIds(planned).get(0), "{\"done\":true,\"actualReps\":5}"), 409,
				"WORKOUT_STATUS_CONFLICT");

		logSet(id, sets.get(0), "{\"done\":true,\"actualReps\":5}").andExpect(status().isOk());
		act(id, "finish", null).andExpect(status().isOk());
		expectCode(logSet(id, sets.get(1), "{\"done\":true,\"actualReps\":5}"), 409, "WORKOUT_STATUS_CONFLICT");
	}

}
