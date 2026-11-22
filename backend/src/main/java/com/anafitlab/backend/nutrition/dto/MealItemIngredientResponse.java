package com.anafitlab.backend.nutrition.dto;

import java.math.BigDecimal;
import java.util.UUID;

public record MealItemIngredientResponse(UUID id, UUID foodId, String foodName, FoodOwner foodOwner,
		boolean foodDeleted, BigDecimal quantityG, BigDecimal portionCount, BigDecimal originalQuantityG,
		boolean addedByClient, boolean removed, NutrientsResponse nutrients) {
}
