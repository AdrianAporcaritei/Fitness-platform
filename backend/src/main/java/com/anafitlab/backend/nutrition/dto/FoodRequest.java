package com.anafitlab.backend.nutrition.dto;

import java.math.BigDecimal;
import java.math.RoundingMode;

import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/**
 * Body of create and full replacement. Numbers are rounded to 1 decimal here, so validation, storage and
 * the response all see the stored value. The macro sum and the "portion name and grams together" rules
 * are cross-field and live in the service.
 */
public record FoodRequest(@NotBlank(message = "REQUIRED") @Size(max = 120, message = "TOO_LONG") String name,
		@NotNull(message = "REQUIRED") @DecimalMin(value = "0", message = "OUT_OF_RANGE") @DecimalMax(value = "900", message = "OUT_OF_RANGE") BigDecimal kcal100g,
		@NotNull(message = "REQUIRED") @DecimalMin(value = "0", message = "OUT_OF_RANGE") @DecimalMax(value = "100", message = "OUT_OF_RANGE") BigDecimal protein100g,
		@NotNull(message = "REQUIRED") @DecimalMin(value = "0", message = "OUT_OF_RANGE") @DecimalMax(value = "100", message = "OUT_OF_RANGE") BigDecimal carbs100g,
		@NotNull(message = "REQUIRED") @DecimalMin(value = "0", message = "OUT_OF_RANGE") @DecimalMax(value = "100", message = "OUT_OF_RANGE") BigDecimal fat100g,
		@DecimalMin(value = "0", message = "OUT_OF_RANGE") @DecimalMax(value = "100", message = "OUT_OF_RANGE") BigDecimal fibre100g,
		@Size(max = 30, message = "TOO_LONG") String portionName,
		@DecimalMin(value = "1", message = "OUT_OF_RANGE") @DecimalMax(value = "2000", message = "OUT_OF_RANGE") BigDecimal portionG) {

	public FoodRequest {
		name = name == null ? null : name.strip();
		kcal100g = scaled(kcal100g);
		protein100g = scaled(protein100g);
		carbs100g = scaled(carbs100g);
		fat100g = scaled(fat100g);
		fibre100g = scaled(fibre100g);
		portionName = portionName == null || portionName.isBlank() ? null : portionName.strip();
		portionG = scaled(portionG);
	}

	private static BigDecimal scaled(BigDecimal value) {
		return value == null ? null : value.setScale(1, RoundingMode.HALF_UP);
	}

}
