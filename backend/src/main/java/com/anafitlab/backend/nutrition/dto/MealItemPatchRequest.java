package com.anafitlab.backend.nutrition.dto;

import java.math.BigDecimal;
import java.math.RoundingMode;

import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;

/**
 * One change to a meal item: exactly one non-null field (an explicit null counts as absent). Which fields fit the
 * item's kind, and who may send {@code removed}, is checked by the service.
 */
public record MealItemPatchRequest(
		@DecimalMin(value = "1", message = "OUT_OF_RANGE") @DecimalMax(value = "5000", message = "OUT_OF_RANGE") BigDecimal quantityG,
		@DecimalMin(value = "0.25", message = "OUT_OF_RANGE") @DecimalMax(value = "50", message = "OUT_OF_RANGE") BigDecimal portionCount,
		@DecimalMin(value = "0.25", message = "OUT_OF_RANGE") @DecimalMax(value = "20", message = "OUT_OF_RANGE") BigDecimal servings,
		Boolean removed) {

	public MealItemPatchRequest {
		quantityG = quantityG == null ? null : quantityG.setScale(1, RoundingMode.HALF_UP);
		portionCount = portionCount == null ? null : portionCount.setScale(2, RoundingMode.HALF_UP);
		servings = servings == null ? null : servings.setScale(2, RoundingMode.HALF_UP);
	}

	/** How many fields were sent with a value. */
	public int fieldCount() {
		int count = 0;
		for (Object value : new Object[] { quantityG, portionCount, servings, removed }) {
			if (value != null) {
				count++;
			}
		}
		return count;
	}

}
