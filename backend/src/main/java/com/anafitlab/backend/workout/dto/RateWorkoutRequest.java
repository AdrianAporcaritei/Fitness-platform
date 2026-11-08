package com.anafitlab.backend.workout.dto;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;

public record RateWorkoutRequest(
		@NotNull(message = "REQUIRED") @Min(value = 1, message = "OUT_OF_RANGE") @Max(value = 5, message = "OUT_OF_RANGE") Integer rating) {

}
