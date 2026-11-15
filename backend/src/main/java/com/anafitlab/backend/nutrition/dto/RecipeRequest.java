package com.anafitlab.backend.nutrition.dto;

import java.util.List;

import com.anafitlab.backend.nutrition.entity.RecipeVisibility;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/** Body of create and full replacement. The ingredient count (1-50) is checked by the validator. */
public record RecipeRequest(@NotBlank(message = "REQUIRED") @Size(max = 120, message = "TOO_LONG") String title,
		@Size(max = 2000, message = "TOO_LONG") String description,
		@Size(max = 5000, message = "TOO_LONG") String instructions,
		@NotNull(message = "REQUIRED") @Min(value = 1, message = "OUT_OF_RANGE") @Max(value = 50, message = "OUT_OF_RANGE") Integer servings,
		@Min(value = 0, message = "OUT_OF_RANGE") @Max(value = 1440, message = "OUT_OF_RANGE") Integer prepMinutes,
		@Min(value = 0, message = "OUT_OF_RANGE") @Max(value = 1440, message = "OUT_OF_RANGE") Integer cookMinutes,
		@NotNull(message = "REQUIRED") RecipeVisibility visibility,
		@NotNull(message = "REQUIRED") @Valid List<@NotNull(message = "REQUIRED") @Valid RecipeIngredientRequest> ingredients) {

	public RecipeRequest {
		title = title == null ? null : title.strip();
		description = blankToNull(description);
		instructions = blankToNull(instructions);
	}

	private static String blankToNull(String value) {
		return value == null || value.isBlank() ? null : value.strip();
	}

}
