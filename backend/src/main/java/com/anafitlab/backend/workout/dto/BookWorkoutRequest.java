package com.anafitlab.backend.workout.dto;

import java.time.LocalDate;
import java.util.UUID;

import jakarta.validation.constraints.NotNull;

public record BookWorkoutRequest(
		@NotNull(message = "REQUIRED") UUID clientId,
		@NotNull(message = "REQUIRED") UUID workoutId,
		@NotNull(message = "REQUIRED") LocalDate date,
		String startTime, Integer durationMinutes) {

}
