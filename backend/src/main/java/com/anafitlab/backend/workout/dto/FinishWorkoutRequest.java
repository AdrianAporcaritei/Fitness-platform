package com.anafitlab.backend.workout.dto;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.Size;

/** Everything optional: effort 1-10, a rating 1-5 (stored as feedback) and a comment (the client notes). */
public record FinishWorkoutRequest(
		@Min(value = 1, message = "OUT_OF_RANGE") @Max(value = 10, message = "OUT_OF_RANGE") Integer perceivedExertion,
		@Min(value = 1, message = "OUT_OF_RANGE") @Max(value = 5, message = "OUT_OF_RANGE") Integer rating,
		@Size(max = 2000, message = "TOO_LONG") String comment) {

	public FinishWorkoutRequest {
		comment = Notes.clean(comment);
	}

}
