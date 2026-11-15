package com.anafitlab.backend.nutrition.dto;

import java.math.BigDecimal;
import java.util.UUID;

public record RecipeIngredientResponse(UUID id, UUID foodId, String foodName, FoodOwner foodOwner,
		boolean foodDeleted, String portionName, BigDecimal portionG, BigDecimal quantityG, BigDecimal portionCount,
		BigDecimal kcal, BigDecimal proteinG, BigDecimal carbsG, BigDecimal fatG, BigDecimal fibreG) {
}
