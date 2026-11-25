package com.anafitlab.backend.nutrition.service;

import java.math.BigDecimal;

import com.anafitlab.backend.profile.entity.ActivityLevel;
import com.anafitlab.backend.profile.entity.BmrFormula;
import com.anafitlab.backend.profile.entity.Sex;

/** Inputs of {@link NutritionCalculator#calculate}. {@code bodyFatPct} may be null unless the formula needs lean mass. */
public record CalculationInput(BmrFormula formula, Sex sex, int ageYears, BigDecimal weightKg, BigDecimal heightCm,
		BigDecimal bodyFatPct, ActivityLevel activity, int adjustmentPct, BigDecimal proteinGPerKg,
		BigDecimal fatGPerKg) {
}
