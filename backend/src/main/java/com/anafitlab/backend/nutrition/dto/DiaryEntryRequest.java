package com.anafitlab.backend.nutrition.dto;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.UUID;

import com.anafitlab.backend.nutrition.entity.MealType;

import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotNull;

/**
 * An extra to log: foodId with exactly one of quantityG or portionCount, or recipeId with servings. The rules that
 * depend on the kind or on the food live in the service.
 */
public record DiaryEntryRequest(@NotNull(message = "REQUIRED") MealType mealType, UUID foodId, UUID recipeId,
		@DecimalMin(value = "1", message = "OUT_OF_RANGE") @DecimalMax(value = "5000", message = "OUT_OF_RANGE") BigDecimal quantityG,
		@DecimalMin(value = "0.25", message = "OUT_OF_RANGE") @DecimalMax(value = "50", message = "OUT_OF_RANGE") BigDecimal portionCount,
		@DecimalMin(value = "0.25", message = "OUT_OF_RANGE") @DecimalMax(value = "20", message = "OUT_OF_RANGE") BigDecimal servings) {

	public DiaryEntryRequest {
		quantityG = quantityG == null ? null : quantityG.setScale(1, RoundingMode.HALF_UP);
		portionCount = portionCount == null ? null : portionCount.setScale(2, RoundingMode.HALF_UP);
		servings = servings == null ? null : servings.setScale(2, RoundingMode.HALF_UP);
	}

}
