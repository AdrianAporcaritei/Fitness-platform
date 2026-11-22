package com.anafitlab.backend.nutrition.dto;

import java.math.BigDecimal;

import jakarta.validation.Valid;
import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;

/** A target to save; with {@code calculation} the server recalculates and stores how it got there. */
public record NutritionTargetRequest(
		@NotNull(message = "REQUIRED") @Min(value = 800, message = "OUT_OF_RANGE") @Max(value = 6000, message = "OUT_OF_RANGE") Integer kcal,
		@NotNull(message = "REQUIRED") @DecimalMin(value = "0", message = "OUT_OF_RANGE") @DecimalMax(value = "1000", message = "OUT_OF_RANGE") @Digits(integer = 4, fraction = 1, message = "OUT_OF_RANGE") BigDecimal proteinG,
		@NotNull(message = "REQUIRED") @DecimalMin(value = "0", message = "OUT_OF_RANGE") @DecimalMax(value = "1000", message = "OUT_OF_RANGE") @Digits(integer = 4, fraction = 1, message = "OUT_OF_RANGE") BigDecimal carbsG,
		@NotNull(message = "REQUIRED") @DecimalMin(value = "0", message = "OUT_OF_RANGE") @DecimalMax(value = "1000", message = "OUT_OF_RANGE") @Digits(integer = 4, fraction = 1, message = "OUT_OF_RANGE") BigDecimal fatG,
		@Valid NutritionCalculationRequest calculation) {
}
