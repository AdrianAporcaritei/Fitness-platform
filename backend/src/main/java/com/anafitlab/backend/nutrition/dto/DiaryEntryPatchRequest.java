package com.anafitlab.backend.nutrition.dto;

import java.math.BigDecimal;
import java.math.RoundingMode;

import com.anafitlab.backend.nutrition.entity.MealType;

import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;

/** Any of mealType and one amount (at least one field). Which amount fits the entry's kind is checked by the service. */
public record DiaryEntryPatchRequest(MealType mealType,
		@DecimalMin(value = "1", message = "OUT_OF_RANGE") @DecimalMax(value = "5000", message = "OUT_OF_RANGE") BigDecimal quantityG,
		@DecimalMin(value = "0.25", message = "OUT_OF_RANGE") @DecimalMax(value = "50", message = "OUT_OF_RANGE") BigDecimal portionCount,
		@DecimalMin(value = "0.25", message = "OUT_OF_RANGE") @DecimalMax(value = "20", message = "OUT_OF_RANGE") BigDecimal servings) {

	public DiaryEntryPatchRequest {
		quantityG = quantityG == null ? null : quantityG.setScale(1, RoundingMode.HALF_UP);
		portionCount = portionCount == null ? null : portionCount.setScale(2, RoundingMode.HALF_UP);
		servings = servings == null ? null : servings.setScale(2, RoundingMode.HALF_UP);
	}

	public boolean isEmpty() {
		return mealType == null && quantityG == null && portionCount == null && servings == null;
	}

}
