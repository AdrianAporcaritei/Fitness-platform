package com.anafitlab.backend.workout.dto;

import java.math.BigDecimal;
import java.math.RoundingMode;

import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;

/** Ticks (done = true, actualReps required) or unticks (done = false, values ignored and cleared) one set. */
public record LogSetRequest(
		@NotNull(message = "REQUIRED") Boolean done,
		@Min(value = 0, message = "OUT_OF_RANGE") @Max(value = 100, message = "OUT_OF_RANGE") Integer actualReps,
		@DecimalMin(value = "0", message = "OUT_OF_RANGE") @DecimalMax(value = "1000", message = "OUT_OF_RANGE") BigDecimal actualWeightKg,
		@DecimalMin(value = "1", message = "OUT_OF_RANGE") @DecimalMax(value = "10", message = "OUT_OF_RANGE") BigDecimal actualRpe) {

	public LogSetRequest {
		actualWeightKg = actualWeightKg == null ? null : actualWeightKg.setScale(2, RoundingMode.HALF_UP);
	}

}
