package com.anafitlab.backend.workout;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.time.LocalDate;

import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;

import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.workout.entity.WorkoutStatus;
import com.anafitlab.backend.workout.service.WorkoutTransitions;
import com.anafitlab.backend.workout.service.WorkoutTransitions.Action;

class WorkoutTransitionsTest {

	private static final LocalDate TODAY = LocalDate.of(2026, 11, 17);

	@Test
	void allowedTransitions() {
		assertEquals(WorkoutStatus.IN_PROGRESS, WorkoutTransitions.next(WorkoutStatus.PLANNED, Action.START));
		assertEquals(WorkoutStatus.PLANNED, WorkoutTransitions.next(WorkoutStatus.IN_PROGRESS, Action.CANCEL));
		assertEquals(WorkoutStatus.SKIPPED, WorkoutTransitions.next(WorkoutStatus.PLANNED, Action.SKIP));
		assertEquals(WorkoutStatus.IN_PROGRESS, WorkoutTransitions.next(WorkoutStatus.IN_PROGRESS, Action.LOG_SET));
		assertEquals(WorkoutStatus.COMPLETED, WorkoutTransitions.next(WorkoutStatus.IN_PROGRESS, Action.FINISH));
		assertEquals(WorkoutStatus.COMPLETED, WorkoutTransitions.next(WorkoutStatus.COMPLETED, Action.RATE));
	}

	@Test
	void skipInProgressConflicts() {
		assertConflict(WorkoutStatus.IN_PROGRESS, Action.SKIP);
	}

	@Test
	void finishPlannedConflicts() {
		assertConflict(WorkoutStatus.PLANNED, Action.FINISH);
	}

	@Test
	void rateSkippedConflicts() {
		assertConflict(WorkoutStatus.SKIPPED, Action.RATE);
	}

	@Test
	void anyActionOnSkippedConflicts() {
		for (Action action : Action.values()) {
			assertConflict(WorkoutStatus.SKIPPED, action);
		}
	}

	@Test
	void everyPairOutsideTheTableConflicts() {
		for (WorkoutStatus from : WorkoutStatus.values()) {
			for (Action action : Action.values()) {
				boolean allowed = (from == WorkoutStatus.PLANNED && (action == Action.START || action == Action.SKIP))
						|| (from == WorkoutStatus.IN_PROGRESS && (action == Action.CANCEL || action == Action.LOG_SET
								|| action == Action.FINISH))
						|| (from == WorkoutStatus.COMPLETED && action == Action.RATE);
				if (!allowed) {
					assertConflict(from, action);
				}
			}
		}
	}

	@Test
	void missedOnlyForPlannedBeforeToday() {
		assertTrue(WorkoutTransitions.missed(WorkoutStatus.PLANNED, TODAY.minusDays(1), TODAY));
		assertFalse(WorkoutTransitions.missed(WorkoutStatus.PLANNED, TODAY, TODAY));
		assertFalse(WorkoutTransitions.missed(WorkoutStatus.COMPLETED, TODAY.minusDays(1), TODAY));
		assertFalse(WorkoutTransitions.missed(WorkoutStatus.IN_PROGRESS, TODAY.minusDays(1), TODAY));
	}

	private static void assertConflict(WorkoutStatus from, Action action) {
		ApiException e = assertThrows(ApiException.class, () -> WorkoutTransitions.next(from, action));
		assertEquals(HttpStatus.CONFLICT, e.status());
		assertEquals("WORKOUT_STATUS_CONFLICT", e.code());
	}

}
