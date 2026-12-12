package com.anafitlab.backend.workout;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.workout.dto.ClientWorkoutSummary;
import com.anafitlab.backend.workout.repository.ClientWorkoutQuery;
import com.anafitlab.backend.workout.repository.ExerciseLineQuery;
import com.anafitlab.backend.workout.service.ExerciseLine;

/** The workout reads the client overview is built on. */
class OverviewWorkoutQueriesTest extends ClientWorkoutFixtures {

	private static final LocalDate TODAY = LocalDate.parse("2026-03-04");

	@Autowired
	ClientWorkoutQuery workouts;

	@Autowired
	ExerciseLineQuery lines;

	@BeforeEach
	void pair() {
		setUpPair();
	}

	@Test
	void betweenIncludesEveryStatusAndFiltersByCoach() {
		AppUser other = fixtures.user(Role.COACH, UserStatus.ACTIVE, "other@x.test");
		workoutOf(coach, "A planned", "2026-03-02");
		workout(client, "A done", "2026-03-03", null, "COMPLETED", Instant.parse("2026-03-03T10:00:00Z"), BENCH);
		workout(client, "A running", "2026-03-04", null, "IN_PROGRESS", Instant.parse("2026-03-04T10:00:00Z"), BENCH);
		workoutOf(other, "B planned", "2026-03-05");
		workoutOf(coach, "A outside", "2026-03-09");

		List<ClientWorkoutSummary> mine = workouts.between(client.getId(), coach.getId(), LocalDate.parse("2026-03-02"),
				LocalDate.parse("2026-03-08"), TODAY);
		List<ClientWorkoutSummary> all = workouts.between(client.getId(), null, LocalDate.parse("2026-03-02"),
				LocalDate.parse("2026-03-08"), TODAY);

		assertEquals(List.of("A planned", "A done", "A running"), mine.stream().map(ClientWorkoutSummary::name).toList());
		assertEquals(4, all.size());
	}

	@Test
	void firstPlannedFromIncludesToday() {
		UUID today = workoutOf(coach, "Today", "2026-03-04");
		workoutOf(coach, "Tomorrow", "2026-03-05");
		workoutOf(coach, "Yesterday", "2026-03-03");

		assertEquals(today, workouts.firstPlannedFrom(client.getId(), coach.getId(), TODAY).orElseThrow().id());
	}

	@Test
	void linesUseActualsForCompleted() {
		UUID done = workout(client, "Done", "2026-03-03", null, "COMPLETED", Instant.parse("2026-03-03T10:00:00Z"),
				BENCH, INCLINE);
		tick(done, 1, 1, 5, "100", null);
		tick(done, 1, 2, 5, "100", null);
		UUID planned = workout(client, "Planned", "2026-03-06", null);

		Map<UUID, List<ExerciseLine>> result = lines.lines(List.of(done, planned));

		List<ExerciseLine> doneLines = result.get(done);
		assertEquals(2, doneLines.size());
		assertEquals(2, doneLines.get(0).sets());
		assertEquals(5, doneLines.get(0).reps());
		assertEquals(0, new BigDecimal("100").compareTo(doneLines.get(0).kg()));
		// Second exercise has no logged set: still listed.
		assertEquals(0, doneLines.get(1).sets());
		assertNull(doneLines.get(1).reps());
		ExerciseLine plannedLine = result.get(planned).get(0);
		assertEquals(2, plannedLine.sets());
		assertEquals(10, plannedLine.reps());
		assertEquals(0, new BigDecimal("50").compareTo(plannedLine.kg()));
		assertEquals(Map.of(), lines.lines(List.of()));
	}

}
