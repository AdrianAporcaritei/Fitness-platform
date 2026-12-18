package com.anafitlab.backend.review.dto;

import com.anafitlab.backend.review.entity.NutritionVerdict;

import jakarta.validation.constraints.NotNull;

/** The message is optional; it is trimmed and its length checked in the service (blank is stored as null). */
public record SetNutritionDayReviewRequest(@NotNull(message = "REQUIRED") NutritionVerdict verdict, String message) {

}
