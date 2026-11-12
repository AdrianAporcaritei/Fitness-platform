package com.anafitlab.backend.profile.dto;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;

import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

/**
 * Body of create and full replacement. Numbers are rounded here (weight to 2 decimals, the rest to 1), so
 * validation, storage and the response all see the stored value. The "at least one number" and "not in the
 * future" rules need the client's timezone and live in the service.
 */
public record SaveMeasurementRequest(@NotNull(message = "REQUIRED") LocalDate measuredOn,
		@DecimalMin(value = "20", message = "OUT_OF_RANGE") @DecimalMax(value = "400", message = "OUT_OF_RANGE") BigDecimal weightKg,
		@DecimalMin(value = "2", message = "OUT_OF_RANGE") @DecimalMax(value = "70", message = "OUT_OF_RANGE") BigDecimal bodyFatPct,
		@DecimalMin(value = "1", message = "OUT_OF_RANGE") @DecimalMax(value = "300", message = "OUT_OF_RANGE") BigDecimal fatMassKg,
		@DecimalMin(value = "10", message = "OUT_OF_RANGE") @DecimalMax(value = "90", message = "OUT_OF_RANGE") BigDecimal musclePct,
		@DecimalMin(value = "5", message = "OUT_OF_RANGE") @DecimalMax(value = "250", message = "OUT_OF_RANGE") BigDecimal muscleMassKg,
		@DecimalMin(value = "10", message = "OUT_OF_RANGE") @DecimalMax(value = "300", message = "OUT_OF_RANGE") BigDecimal waistCm,
		@DecimalMin(value = "10", message = "OUT_OF_RANGE") @DecimalMax(value = "300", message = "OUT_OF_RANGE") BigDecimal hipsCm,
		@DecimalMin(value = "10", message = "OUT_OF_RANGE") @DecimalMax(value = "300", message = "OUT_OF_RANGE") BigDecimal chestCm,
		@DecimalMin(value = "10", message = "OUT_OF_RANGE") @DecimalMax(value = "300", message = "OUT_OF_RANGE") BigDecimal armCm,
		@DecimalMin(value = "10", message = "OUT_OF_RANGE") @DecimalMax(value = "300", message = "OUT_OF_RANGE") BigDecimal thighCm,
		@Size(max = 1000, message = "TOO_LONG") String notes) {

	public SaveMeasurementRequest {
		weightKg = scaled(weightKg, 2);
		bodyFatPct = scaled(bodyFatPct, 1);
		fatMassKg = scaled(fatMassKg, 1);
		musclePct = scaled(musclePct, 1);
		muscleMassKg = scaled(muscleMassKg, 1);
		waistCm = scaled(waistCm, 1);
		hipsCm = scaled(hipsCm, 1);
		chestCm = scaled(chestCm, 1);
		armCm = scaled(armCm, 1);
		thighCm = scaled(thighCm, 1);
		notes = notes == null || notes.isBlank() ? null : notes.strip();
	}

	private static BigDecimal scaled(BigDecimal value, int scale) {
		return value == null ? null : value.setScale(scale, RoundingMode.HALF_UP);
	}

	/** True when at least one of the ten numbers is present. */
	public boolean hasValue() {
		return weightKg != null || bodyFatPct != null || fatMassKg != null || musclePct != null
				|| muscleMassKg != null || waistCm != null || hipsCm != null || chestCm != null
				|| armCm != null || thighCm != null;
	}

}
