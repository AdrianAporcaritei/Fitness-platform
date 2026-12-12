package com.anafitlab.backend.overview.dto;

import java.math.BigDecimal;
import java.util.List;

import com.anafitlab.backend.nutrition.entity.MealType;

/** name is null on a day without a plan; foods holds at most 3 names. */
public record OverviewMealResponse(String name, MealType mealType, List<String> foods, int moreFoods, BigDecimal kcal,
		boolean eaten) {
}
