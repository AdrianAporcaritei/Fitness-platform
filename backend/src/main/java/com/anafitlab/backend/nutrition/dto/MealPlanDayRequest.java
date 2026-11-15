package com.anafitlab.backend.nutrition.dto;

import java.util.List;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/** Full replacement of one day. The meal and item counts are checked by the validator. */
public record MealPlanDayRequest(@Size(max = 2000, message = "TOO_LONG") String notes,
		@NotNull(message = "REQUIRED") @Valid List<@NotNull(message = "REQUIRED") @Valid MealRequest> meals) {

	public MealPlanDayRequest {
		notes = notes == null || notes.isBlank() ? null : notes.strip();
	}

}
