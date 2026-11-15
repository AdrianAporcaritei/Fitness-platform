package com.anafitlab.backend.nutrition.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

/** Body of a template's name and description change. */
public record MealPlanDetailsRequest(@NotBlank(message = "REQUIRED") @Size(max = 120, message = "TOO_LONG") String name,
		@Size(max = 2000, message = "TOO_LONG") String description) {

	public MealPlanDetailsRequest {
		name = name == null ? null : name.strip();
		description = description == null || description.isBlank() ? null : description.strip();
	}

}
