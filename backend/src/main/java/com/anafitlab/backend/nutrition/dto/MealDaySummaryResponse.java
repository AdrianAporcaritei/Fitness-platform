package com.anafitlab.backend.nutrition.dto;

import java.time.LocalDate;
import java.util.UUID;

public record MealDaySummaryResponse(LocalDate date, UUID planId, NutrientsResponse totals) {
}
