package com.anafitlab.backend.nutrition.dto;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

import com.anafitlab.backend.nutrition.entity.MealPlanStatus;

public record ClientMealDayResponse(LocalDate date, LocalDate today, UUID planId, String planName,
		MealPlanStatus planStatus, int dayIndex, String notes, boolean editable, List<MealResponse> meals, NutrientsResponse totals,
		DayTargetResponse target) {
}
