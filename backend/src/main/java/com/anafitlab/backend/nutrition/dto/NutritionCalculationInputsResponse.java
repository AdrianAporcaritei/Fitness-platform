package com.anafitlab.backend.nutrition.dto;

import java.math.BigDecimal;
import java.time.LocalDate;

import com.anafitlab.backend.profile.entity.ActivityLevel;
import com.anafitlab.backend.profile.entity.Sex;

/** The values a calculation used. Body fat and its date are null when the formula does not use it. */
public record NutritionCalculationInputsResponse(BigDecimal weightKg, LocalDate weightMeasuredOn, BigDecimal heightCm,
		int ageYears, Sex sex, ActivityLevel activityLevel, BigDecimal bodyFatPct, LocalDate bodyFatMeasuredOn,
		int adjustmentPct, BigDecimal proteinGPerKg, BigDecimal fatGPerKg) {
}
