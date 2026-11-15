package com.anafitlab.backend.nutrition.dto;

import java.util.List;
import java.util.UUID;

import com.anafitlab.backend.nutrition.entity.MealType;

/** timeOfDay is HH:mm. */
public record MealResponse(UUID id, MealType mealType, String name, String timeOfDay, List<MealItemResponse> items,
		NutrientsResponse totals) {
}
