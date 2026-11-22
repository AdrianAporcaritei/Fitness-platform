package com.anafitlab.backend.nutrition.dto;

import java.math.BigDecimal;
import java.util.List;
import java.util.UUID;

import com.anafitlab.backend.nutrition.entity.MealItemKind;

/** The food fields are null for a RECIPE item and the recipe fields are null for a FOOD item. */
public record MealItemResponse(UUID id, MealItemKind kind, UUID foodId, String foodName, FoodOwner foodOwner,
		Boolean foodDeleted, String portionName, BigDecimal portionG, BigDecimal quantityG, BigDecimal portionCount,
		UUID recipeId, String recipeTitle, Boolean recipeDeleted, BigDecimal servings, BigDecimal originalQuantityG,
		BigDecimal originalPortionCount, BigDecimal originalServings, boolean addedByClient, boolean removed,
		NutrientsResponse nutrients,
		List<MealItemIngredientResponse> ingredients) {
}
