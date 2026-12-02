package com.anafitlab.backend.nutrition.dto;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

import com.anafitlab.backend.nutrition.entity.MealType;

/** timeOfDay is HH:mm. eatenAt is null on templates and on meals not ticked. */
public record MealResponse(UUID id, MealType mealType, String name, String timeOfDay, Instant eatenAt,
		List<MealItemResponse> items, NutrientsResponse totals) {
}
