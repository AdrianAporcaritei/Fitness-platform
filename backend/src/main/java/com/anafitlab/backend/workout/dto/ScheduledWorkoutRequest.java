package com.anafitlab.backend.workout.dto;

import java.time.LocalDate;
import java.util.List;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record ScheduledWorkoutRequest(
		@NotBlank(message = "REQUIRED") @Size(max = 120, message = "TOO_LONG") String name,
		@Size(max = 2000, message = "TOO_LONG") String description,
		@NotNull(message = "REQUIRED") List<@NotNull(message = "REQUIRED") @Valid WorkoutExerciseRequest> exercises,
		@NotNull(message = "REQUIRED") LocalDate scheduledDate,
		String startTime, Integer durationMinutes) {

	/** The name, description and exercises as a library-style request (trimmed like {@link WorkoutRequest}). */
	public WorkoutRequest content() {
		return new WorkoutRequest(name, description, exercises);
	}

}
