package com.anafitlab.backend.workout.dto;

import java.util.List;
import java.util.UUID;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record WorkoutExerciseRequest(
		@NotNull(message = "REQUIRED") UUID exerciseId,
		@Min(value = 1, message = "OUT_OF_RANGE") Integer supersetGroup,
		@Min(value = 0, message = "OUT_OF_RANGE") @Max(value = 600, message = "OUT_OF_RANGE") Integer restSeconds,
		@Size(max = 1000, message = "TOO_LONG") String coachNotes,
		@NotNull(message = "REQUIRED") List<@NotNull(message = "REQUIRED") @Valid WorkoutSetRequest> sets) {

	public WorkoutExerciseRequest {
		coachNotes = coachNotes == null ? null : coachNotes.strip();
		if (coachNotes != null && coachNotes.isEmpty()) {
			coachNotes = null;
		}
	}

}
