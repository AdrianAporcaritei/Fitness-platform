package com.anafitlab.backend.nutrition.dto;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.UUID;

import com.anafitlab.backend.nutrition.entity.MealItemKind;

import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotNull;

/**
 * FOOD: foodId plus exactly one of quantityG or portionCount. RECIPE: recipeId plus servings. The rules that
 * depend on the kind or on the food live in the validator.
 */
public record MealItemRequest(@NotNull(message = "REQUIRED") MealItemKind kind, UUID foodId,
		@DecimalMin(value = "1", message = "OUT_OF_RANGE") @DecimalMax(value = "5000", message = "OUT_OF_RANGE") BigDecimal quantityG,
		@DecimalMin(value = "0.25", message = "OUT_OF_RANGE") @DecimalMax(value = "50", message = "OUT_OF_RANGE") BigDecimal portionCount,
		UUID recipeId,
		@DecimalMin(value = "0.25", message = "OUT_OF_RANGE") @DecimalMax(value = "20", message = "OUT_OF_RANGE") BigDecimal servings) {

	public MealItemRequest {
		quantityG = quantityG == null ? null : quantityG.setScale(1, RoundingMode.HALF_UP);
		portionCount = portionCount == null ? null : portionCount.setScale(2, RoundingMode.HALF_UP);
		servings = servings == null ? null : servings.setScale(2, RoundingMode.HALF_UP);
	}

}
