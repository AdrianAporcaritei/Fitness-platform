package com.anafitlab.backend.nutrition.dto;

import java.math.BigDecimal;

import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;

/** Calculation parameters; an absent value takes its default (the goal-based adjustment, 1.8 and 0.8 g/kg). */
public record NutritionCalculationRequest(
		@Min(value = -40, message = "OUT_OF_RANGE") @Max(value = 40, message = "OUT_OF_RANGE") Integer adjustmentPct,
		@DecimalMin(value = "0.5", message = "OUT_OF_RANGE") @DecimalMax(value = "4.0", message = "OUT_OF_RANGE") @Digits(integer = 1, fraction = 1, message = "OUT_OF_RANGE") BigDecimal proteinGPerKg,
		@DecimalMin(value = "0.3", message = "OUT_OF_RANGE") @DecimalMax(value = "2.0", message = "OUT_OF_RANGE") @Digits(integer = 1, fraction = 1, message = "OUT_OF_RANGE") BigDecimal fatGPerKg) {
}
