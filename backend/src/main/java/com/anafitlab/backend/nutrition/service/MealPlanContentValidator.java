package com.anafitlab.backend.nutrition.service;

import java.math.BigDecimal;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

import org.springframework.stereotype.Component;

import com.anafitlab.backend.common.error.FieldValidationException;
import com.anafitlab.backend.common.error.FieldValidationException.FieldViolation;
import com.anafitlab.backend.nutrition.dto.MealItemRequest;
import com.anafitlab.backend.nutrition.dto.MealPlanDayRequest;
import com.anafitlab.backend.nutrition.dto.MealRequest;
import com.anafitlab.backend.nutrition.entity.Food;
import com.anafitlab.backend.nutrition.entity.MealItemKind;
import com.anafitlab.backend.nutrition.entity.MealType;
import com.anafitlab.backend.nutrition.entity.Recipe;

/** Cross-field and content-dependent rules of a day; single-field rules are Bean Validation on the request. */
@Component
public class MealPlanContentValidator {

	static final int MAX_MEALS = 8;

	static final int MAX_ITEMS = 30;

	public record ResolvedMeal(MealType type, String name, LocalTime time, List<ResolvedItem> items) {
	}

	/** quantityG is the grams to store (from portions when portionCount is set). */
	public record ResolvedItem(MealItemKind kind, Food food, BigDecimal quantityG, BigDecimal portionCount,
			Recipe recipe, BigDecimal servings) {
	}

	/** Cheap count check, run before any lookup. */
	public void checkShape(MealPlanDayRequest request) {
		if (request.meals().size() > MAX_MEALS) {
			throw FieldValidationException.of("meals", "TOO_MANY");
		}
		List<FieldViolation> errors = new ArrayList<>();
		for (int m = 0; m < request.meals().size(); m++) {
			if (request.meals().get(m).items().size() > MAX_ITEMS) {
				errors.add(new FieldViolation("meals[" + m + "].items", "TOO_MANY"));
			}
		}
		if (!errors.isEmpty()) {
			throw new FieldValidationException(errors);
		}
	}

	/** Resolves every meal and item, or throws all the field errors together. */
	public List<ResolvedMeal> resolve(MealPlanDayRequest request, Map<UUID, Food> foods, Set<UUID> allowedFoodIds,
			Map<UUID, Recipe> recipes, Set<UUID> allowedRecipeIds) {
		List<FieldViolation> errors = new ArrayList<>();
		List<ResolvedMeal> meals = new ArrayList<>();
		for (int m = 0; m < request.meals().size(); m++) {
			MealRequest meal = request.meals().get(m);
			List<ResolvedItem> items = new ArrayList<>();
			for (int k = 0; k < meal.items().size(); k++) {
				String path = "meals[" + m + "].items[" + k + "]";
				MealItemRequest item = meal.items().get(k);
				items.add(item.kind() == MealItemKind.FOOD ? food(item, path, foods, allowedFoodIds, errors)
						: recipe(item, path, recipes, allowedRecipeIds, errors));
			}
			LocalTime time = meal.timeOfDay() == null ? null : LocalTime.parse(meal.timeOfDay());
			meals.add(new ResolvedMeal(meal.mealType(), meal.name(), time, items));
		}
		if (!errors.isEmpty()) {
			throw new FieldValidationException(errors);
		}
		return meals;
	}

	/** Resolves one item of a single-item request, with bare field names, or throws its field errors. */
	public ResolvedItem resolveItem(MealItemRequest item, Map<UUID, Food> foods, Set<UUID> allowedFoodIds,
			Map<UUID, Recipe> recipes, Set<UUID> allowedRecipeIds) {
		List<FieldViolation> errors = new ArrayList<>();
		ResolvedItem resolved = item.kind() == MealItemKind.FOOD ? food(item, "", foods, allowedFoodIds, errors)
				: recipe(item, "", recipes, allowedRecipeIds, errors);
		if (!errors.isEmpty()) {
			throw new FieldValidationException(errors);
		}
		return resolved;
	}

	private static ResolvedItem food(MealItemRequest item, String path, Map<UUID, Food> foods, Set<UUID> allowed,
			List<FieldViolation> errors) {
		notAllowed(item.recipeId(), FoodAmounts.field(path, "recipeId"), errors);
		notAllowed(item.servings(), FoodAmounts.field(path, "servings"), errors);
		Food food = null;
		if (item.foodId() == null) {
			errors.add(new FieldViolation(FoodAmounts.field(path, "foodId"), "REQUIRED"));
		}
		else if (allowed.contains(item.foodId()) && foods.containsKey(item.foodId())) {
			food = foods.get(item.foodId());
		}
		else {
			errors.add(new FieldViolation(FoodAmounts.field(path, "foodId"), "FOOD_NOT_ALLOWED"));
		}
		BigDecimal grams = FoodAmounts.grams(food, item.quantityG(), item.portionCount(), path, errors);
		return new ResolvedItem(MealItemKind.FOOD, food, grams, item.portionCount(), null, null);
	}

	private static ResolvedItem recipe(MealItemRequest item, String path, Map<UUID, Recipe> recipes,
			Set<UUID> allowed, List<FieldViolation> errors) {
		notAllowed(item.foodId(), FoodAmounts.field(path, "foodId"), errors);
		notAllowed(item.quantityG(), FoodAmounts.field(path, "quantityG"), errors);
		notAllowed(item.portionCount(), FoodAmounts.field(path, "portionCount"), errors);
		Recipe recipe = null;
		if (item.recipeId() == null) {
			errors.add(new FieldViolation(FoodAmounts.field(path, "recipeId"), "REQUIRED"));
		}
		else if (allowed.contains(item.recipeId()) && recipes.containsKey(item.recipeId())) {
			recipe = recipes.get(item.recipeId());
		}
		else {
			errors.add(new FieldViolation(FoodAmounts.field(path, "recipeId"), "RECIPE_NOT_ALLOWED"));
		}
		if (item.servings() == null) {
			errors.add(new FieldViolation(FoodAmounts.field(path, "servings"), "REQUIRED"));
		}
		return new ResolvedItem(MealItemKind.RECIPE, null, null, null, recipe, item.servings());
	}

	private static void notAllowed(Object value, String field, List<FieldViolation> errors) {
		if (value != null) {
			errors.add(new FieldViolation(field, "NOT_ALLOWED"));
		}
	}

}
