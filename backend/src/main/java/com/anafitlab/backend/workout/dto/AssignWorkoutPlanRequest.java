package com.anafitlab.backend.workout.dto;

import java.time.LocalDate;
import java.util.UUID;

import jakarta.validation.constraints.NotNull;

public record AssignWorkoutPlanRequest(@NotNull(message = "REQUIRED") UUID clientId,
		@NotNull(message = "REQUIRED") LocalDate startDate) {
}
