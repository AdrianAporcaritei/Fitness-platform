package com.anafitlab.backend.workout.dto;

import jakarta.validation.constraints.NotNull;

public record MovePlanWorkoutRequest(@NotNull(message = "REQUIRED") Integer dayIndex) {
}
