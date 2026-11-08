package com.anafitlab.backend.workout.service;

import java.time.LocalDate;

import org.springframework.http.HttpStatus;

import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.workout.entity.WorkoutStatus;

/** The status rules of a client's workout, in one place. */
public final class WorkoutTransitions {

	public enum Action {
		START, CANCEL, SKIP, LOG_SET, FINISH, RATE
	}

	private WorkoutTransitions() {
	}

	/** The status after the action, or 409 WORKOUT_STATUS_CONFLICT when the action is not allowed from there. */
	public static WorkoutStatus next(WorkoutStatus from, Action action) {
		return switch (action) {
			case START -> require(from, WorkoutStatus.PLANNED, WorkoutStatus.IN_PROGRESS);
			case CANCEL -> require(from, WorkoutStatus.IN_PROGRESS, WorkoutStatus.PLANNED);
			case SKIP -> require(from, WorkoutStatus.PLANNED, WorkoutStatus.SKIPPED);
			case LOG_SET -> require(from, WorkoutStatus.IN_PROGRESS, WorkoutStatus.IN_PROGRESS);
			case FINISH -> require(from, WorkoutStatus.IN_PROGRESS, WorkoutStatus.COMPLETED);
			case RATE -> require(from, WorkoutStatus.COMPLETED, WorkoutStatus.COMPLETED);
		};
	}

	/** A PLANNED workout dated before the client's today. The only place that decides it. */
	public static boolean missed(WorkoutStatus status, LocalDate scheduledDate, LocalDate today) {
		return status == WorkoutStatus.PLANNED && scheduledDate != null && scheduledDate.isBefore(today);
	}

	private static WorkoutStatus require(WorkoutStatus from, WorkoutStatus expected, WorkoutStatus to) {
		if (from != expected) {
			throw new ApiException(HttpStatus.CONFLICT, "WORKOUT_STATUS_CONFLICT");
		}
		return to;
	}

}
