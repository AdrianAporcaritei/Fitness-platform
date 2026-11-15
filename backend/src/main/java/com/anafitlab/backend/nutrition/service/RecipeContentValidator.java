package com.anafitlab.backend.nutrition.service;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

import org.springframework.stereotype.Component;

import com.anafitlab.backend.common.error.FieldValidationException;
import com.anafitlab.backend.common.error.FieldValidationException.FieldViolation;
import com.anafitlab.backend.nutrition.dto.RecipeIngredientRequest;
import com.anafitlab.backend.nutrition.dto.RecipeRequest;
import com.anafitlab.backend.nutrition.entity.Food;

/** Cross-field and food-dependent rules of a recipe; single-field rules are Bean Validation on the request. */
@Component
public class RecipeContentValidator {

	static final int MAX_INGREDIENTS = 50;

	public record ResolvedIngredient(Food food, BigDecimal quantityG, BigDecimal portionCount) {
	}

	/** Cheap shape check, run before any lookup. */
	public void checkShape(RecipeRequest request) {
		int size = request.ingredients().size();
		if (size == 0) {
			throw FieldValidationException.of("ingredients", "REQUIRED");
		}
		if (size > MAX_INGREDIENTS) {
			throw FieldValidationException.of("ingredients", "TOO_MANY");
		}
	}

	/** Resolves every ingredient to its food and stored grams, or throws all the field errors together. */
	public List<ResolvedIngredient> resolve(RecipeRequest request, Map<UUID, Food> foods, Set<UUID> allowedFoodIds) {
		List<RecipeIngredientRequest> items = request.ingredients();
		List<FieldViolation> errors = new ArrayList<>();
		List<ResolvedIngredient> resolved = new ArrayList<>();
		for (int i = 0; i < items.size(); i++) {
			RecipeIngredientRequest item = items.get(i);
			String path = "ingredients[" + i + "]";
			Food food = foods.get(item.foodId());
			if (food == null || !allowedFoodIds.contains(item.foodId())) {
				errors.add(new FieldViolation(path + ".foodId", "FOOD_NOT_ALLOWED"));
			}
			BigDecimal grams = FoodAmounts.grams(food, item.quantityG(), item.portionCount(), path, errors);
			resolved.add(new ResolvedIngredient(food, grams, item.portionCount()));
		}
		if (!errors.isEmpty()) {
			throw new FieldValidationException(errors);
		}
		return resolved;
	}

}
