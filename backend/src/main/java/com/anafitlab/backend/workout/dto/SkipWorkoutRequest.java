package com.anafitlab.backend.workout.dto;

import jakarta.validation.constraints.Size;

/** Why the client skips a workout; optional, stored in the workout's client notes. */
public record SkipWorkoutRequest(@Size(max = 2000, message = "TOO_LONG") String reason) {

	public SkipWorkoutRequest {
		reason = Notes.clean(reason);
	}

}
