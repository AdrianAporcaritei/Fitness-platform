package com.anafitlab.backend.nutrition.dto;

import java.util.List;

import com.anafitlab.backend.nutrition.entity.MealType;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

/** One meal of a day; timeOfDay is HH:mm. */
public record MealRequest(@NotNull(message = "REQUIRED") MealType mealType,
		@Size(max = 60, message = "TOO_LONG") String name,
		@Pattern(regexp = "^([01]\\d|2[0-3]):[0-5]\\d$", message = "INVALID") String timeOfDay,
		@NotNull(message = "REQUIRED") @Valid List<@NotNull(message = "REQUIRED") @Valid MealItemRequest> items) {

	public MealRequest {
		name = name == null || name.isBlank() ? null : name.strip();
	}

}
