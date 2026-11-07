package com.anafitlab.backend.workout.dto;

import java.time.LocalDate;

import jakarta.validation.constraints.NotNull;

public record ChangePlanStartRequest(@NotNull(message = "REQUIRED") LocalDate startDate) {
}
