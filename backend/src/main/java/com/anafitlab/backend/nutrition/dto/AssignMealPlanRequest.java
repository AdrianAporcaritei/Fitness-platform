package com.anafitlab.backend.nutrition.dto;

import java.time.LocalDate;
import java.util.UUID;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;

public record AssignMealPlanRequest(@NotNull(message = "REQUIRED") UUID clientId,
		@NotNull(message = "REQUIRED") LocalDate startDate,
		@NotNull(message = "REQUIRED") @Min(value = 1, message = "OUT_OF_RANGE") @Max(value = 90, message = "OUT_OF_RANGE") Integer lengthDays) {
}
