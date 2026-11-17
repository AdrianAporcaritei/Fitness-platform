package com.anafitlab.backend.nutrition.dto;

import java.time.LocalDate;
import java.util.List;

public record MealDayRangeResponse(LocalDate today, LocalDate from, LocalDate to, List<MealDaySummaryResponse> days) {
}
