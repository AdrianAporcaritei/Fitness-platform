package com.anafitlab.backend.nutrition.dto;

import com.anafitlab.backend.nutrition.entity.MealType;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

/** The type, name and time of a meal the coach adds to or changes in a client's day; timeOfDay is HH:mm. */
public record ClientMealRequest(@NotNull(message = "REQUIRED") MealType mealType,
		@Size(max = 60, message = "TOO_LONG") String name,
		@Pattern(regexp = "^([01]\\d|2[0-3]):[0-5]\\d$", message = "INVALID") String timeOfDay) {

	public ClientMealRequest {
		name = name == null || name.isBlank() ? null : name.strip();
	}

}
