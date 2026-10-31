package com.anafitlab.backend.workout.dto;

import java.util.List;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record WorkoutRequest(
		@NotBlank(message = "REQUIRED") @Size(max = 120, message = "TOO_LONG") String name,
		@Size(max = 2000, message = "TOO_LONG") String description,
		@NotNull(message = "REQUIRED") List<@NotNull(message = "REQUIRED") @Valid WorkoutExerciseRequest> exercises) {

	public WorkoutRequest {
		name = name == null ? null : name.strip();
		description = description == null ? null : description.strip();
		if (description != null && description.isEmpty()) {
			description = null;
		}
	}

}
