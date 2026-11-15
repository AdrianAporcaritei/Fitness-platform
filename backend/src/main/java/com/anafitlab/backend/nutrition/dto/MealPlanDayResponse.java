package com.anafitlab.backend.nutrition.dto;

import java.util.List;

public record MealPlanDayResponse(int dayIndex, String notes, List<MealResponse> meals, NutrientsResponse totals) {
}
