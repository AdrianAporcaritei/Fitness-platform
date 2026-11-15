package com.anafitlab.backend.nutrition.service;

import java.math.BigDecimal;
import java.math.RoundingMode;

/** The five tracked nutrient values (kcal and grams). */
public record Nutrients(BigDecimal kcal, BigDecimal protein, BigDecimal carbs, BigDecimal fat, BigDecimal fibre) {

	public static final Nutrients ZERO = new Nutrients(BigDecimal.ZERO, BigDecimal.ZERO, BigDecimal.ZERO,
			BigDecimal.ZERO, BigDecimal.ZERO);

	/** Sum without rounding. */
	public Nutrients plus(Nutrients other) {
		return new Nutrients(kcal.add(other.kcal), protein.add(other.protein), carbs.add(other.carbs),
				fat.add(other.fat), fibre.add(other.fibre));
	}

	/** Each value divided by servings, scale 1 HALF_UP. */
	public Nutrients perServing(int servings) {
		BigDecimal n = BigDecimal.valueOf(servings);
		return new Nutrients(div(kcal, n), div(protein, n), div(carbs, n), div(fat, n), div(fibre, n));
	}

	private static BigDecimal div(BigDecimal value, BigDecimal n) {
		return value.divide(n, 1, RoundingMode.HALF_UP);
	}

}
