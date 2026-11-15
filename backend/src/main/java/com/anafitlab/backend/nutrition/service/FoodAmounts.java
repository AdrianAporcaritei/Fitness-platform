package com.anafitlab.backend.nutrition.service;

import java.math.BigDecimal;
import java.util.List;

import com.anafitlab.backend.common.error.FieldValidationException.FieldViolation;
import com.anafitlab.backend.nutrition.entity.Food;

/** The amount rule shared by recipe ingredients and meal items: grams or portions, exactly one. */
final class FoodAmounts {

	private static final BigDecimal MIN_GRAMS = BigDecimal.ONE;

	private static final BigDecimal MAX_GRAMS = BigDecimal.valueOf(5000);

	private FoodAmounts() {
	}

	/**
	 * The grams to store for an amount given as quantityG or portionCount, adding any violation under
	 * {@code path}. Portion rules are checked only when the food is known; null when there is no usable amount.
	 */
	static BigDecimal grams(Food food, BigDecimal quantityG, BigDecimal portionCount, String path,
			List<FieldViolation> errors) {
		if (quantityG != null && portionCount != null) {
			errors.add(new FieldViolation(path + ".portionCount", "ONE_AMOUNT"));
			return null;
		}
		if (quantityG == null && portionCount == null) {
			errors.add(new FieldViolation(path + ".quantityG", "REQUIRED"));
			return null;
		}
		if (portionCount == null || food == null) {
			return quantityG;
		}
		if (food.getPortionG() == null) {
			errors.add(new FieldViolation(path + ".portionCount", "NO_PORTION"));
			return null;
		}
		BigDecimal grams = NutritionMath.gramsFromPortions(food.getPortionG(), portionCount);
		if (grams.compareTo(MIN_GRAMS) < 0 || grams.compareTo(MAX_GRAMS) > 0) {
			errors.add(new FieldViolation(path + ".portionCount", "OUT_OF_RANGE"));
		}
		return grams;
	}

}
