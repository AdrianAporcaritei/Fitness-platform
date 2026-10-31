package com.anafitlab.backend.workout.dto;

import java.math.BigDecimal;
import java.math.RoundingMode;

import com.anafitlab.backend.workout.entity.SetType;

import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;

public record WorkoutSetRequest(
		@NotNull(message = "REQUIRED") SetType setType,
		@NotNull(message = "REQUIRED") @Min(value = 1, message = "OUT_OF_RANGE") @Max(value = 100, message = "OUT_OF_RANGE") Integer reps,
		@DecimalMin(value = "0", message = "OUT_OF_RANGE") @DecimalMax(value = "1000", message = "OUT_OF_RANGE") BigDecimal weightKg,
		@DecimalMin(value = "1", message = "OUT_OF_RANGE") @DecimalMax(value = "10", message = "OUT_OF_RANGE") BigDecimal rpe) {

	public WorkoutSetRequest {
		weightKg = weightKg == null ? null : weightKg.setScale(2, RoundingMode.HALF_UP);
	}

}
