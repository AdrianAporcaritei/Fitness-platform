package com.anafitlab.backend.nutrition.service;

import java.math.BigDecimal;

/** Output of {@link NutritionCalculator#calculate}: BMR and TDEE with 1 decimal, the rest whole numbers. */
public record CalculationResult(BigDecimal bmr, BigDecimal tdee, int adjustmentKcal, int kcal, int proteinG,
		int carbsG, int fatG) {
}
