package com.anafitlab.backend.nutrition.dto;

import jakarta.validation.constraints.NotNull;

/** Tick ({@code true}) or untick ({@code false}) a planned meal. */
public record MealEatenRequest(@NotNull(message = "REQUIRED") Boolean eaten) {
}
