package com.anafitlab.backend.nutrition.service;

import java.math.BigDecimal;
import java.math.RoundingMode;

import com.anafitlab.backend.nutrition.entity.Food;

/** Server-side nutrition maths; the app never calculates nutrition. */
public final class NutritionMath {

	private static final BigDecimal HUNDRED = BigDecimal.valueOf(100);

	private NutritionMath() {
	}

	/** per100g x grams / 100, scale 1 HALF_UP; a null value (e.g. fibre) counts as 0. */
	public static BigDecimal forAmount(BigDecimal per100g, BigDecimal grams) {
		if (per100g == null) {
			return BigDecimal.ZERO.setScale(1);
		}
		return per100g.multiply(grams).divide(HUNDRED, 1, RoundingMode.HALF_UP);
	}

	public static Nutrients forFood(Food food, BigDecimal grams) {
		return new Nutrients(forAmount(food.getKcal100g(), grams), forAmount(food.getProtein100g(), grams),
				forAmount(food.getCarbs100g(), grams), forAmount(food.getFat100g(), grams),
				forAmount(food.getFibre100g(), grams));
	}

	/** Grams scaled from {@code oldServings} to {@code newServings}: grams x new / old, scale 1 HALF_UP. */
	public static BigDecimal rescale(BigDecimal grams, BigDecimal newServings, BigDecimal oldServings) {
		return grams.multiply(newServings).divide(oldServings, 1, RoundingMode.HALF_UP);
	}

	public static BigDecimal gramsFromPortions(BigDecimal portionG, BigDecimal count) {
		return portionG.multiply(count).setScale(1, RoundingMode.HALF_UP);
	}

}
