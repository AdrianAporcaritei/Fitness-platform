package com.anafitlab.backend.workout.dto;

import java.util.UUID;

import jakarta.validation.constraints.NotNull;

public record AddPlanWorkoutRequest(@NotNull(message = "REQUIRED") UUID libraryWorkoutId,
		@NotNull(message = "REQUIRED") Integer dayIndex) {
}
