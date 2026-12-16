package com.anafitlab.backend.review.dto;

import java.time.LocalDate;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;

/** The message is trimmed and its length checked in the service (1-2000 characters after trimming). */
public record CreateWeeklyReviewRequest(@NotNull(message = "REQUIRED") LocalDate weekStart,
		@NotNull(message = "REQUIRED") @Min(value = 1, message = "OUT_OF_RANGE") @Max(value = 5, message = "OUT_OF_RANGE") Integer rating,
		@NotNull(message = "REQUIRED") String message) {

}
