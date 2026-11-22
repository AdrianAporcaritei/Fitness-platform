package com.anafitlab.backend.nutrition.dto;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.UUID;

import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotNull;

/** A food plus exactly one of quantityG or portionCount; the food rules live in the service. */
public record MealItemIngredientAddRequest(@NotNull(message = "REQUIRED") UUID foodId,
		@DecimalMin(value = "1", message = "OUT_OF_RANGE") @DecimalMax(value = "5000", message = "OUT_OF_RANGE") BigDecimal quantityG,
		@DecimalMin(value = "0.25", message = "OUT_OF_RANGE") @DecimalMax(value = "50", message = "OUT_OF_RANGE") BigDecimal portionCount) {

	public MealItemIngredientAddRequest {
		quantityG = quantityG == null ? null : quantityG.setScale(1, RoundingMode.HALF_UP);
		portionCount = portionCount == null ? null : portionCount.setScale(2, RoundingMode.HALF_UP);
	}

}
