package com.anafitlab.backend.workout.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record WorkoutPlanRequest(
		@NotBlank(message = "REQUIRED") @Size(max = 120, message = "TOO_LONG") String name,
		@Size(max = 2000, message = "TOO_LONG") String description) {

	public WorkoutPlanRequest {
		name = name == null ? null : name.strip();
		description = description == null ? null : description.strip();
		if (description != null && description.isEmpty()) {
			description = null;
		}
	}

}
