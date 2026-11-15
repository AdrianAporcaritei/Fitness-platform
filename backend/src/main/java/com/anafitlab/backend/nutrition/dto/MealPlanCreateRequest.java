package com.anafitlab.backend.nutrition.dto;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

/** Body of template creation; cycleDays defaults to 7. */
public record MealPlanCreateRequest(@NotBlank(message = "REQUIRED") @Size(max = 120, message = "TOO_LONG") String name,
		@Size(max = 2000, message = "TOO_LONG") String description,
		@Min(value = 1, message = "OUT_OF_RANGE") @Max(value = 14, message = "OUT_OF_RANGE") Integer cycleDays) {

	public static final int DEFAULT_CYCLE_DAYS = 7;

	public MealPlanCreateRequest {
		name = name == null ? null : name.strip();
		description = description == null || description.isBlank() ? null : description.strip();
		cycleDays = cycleDays == null ? DEFAULT_CYCLE_DAYS : cycleDays;
	}

}
