package com.anafitlab.backend.nutrition.service;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.Collection;
import java.util.Map;
import java.util.UUID;

import org.springframework.stereotype.Component;

import com.anafitlab.backend.nutrition.entity.Food;
import com.anafitlab.backend.nutrition.entity.Meal;
import com.anafitlab.backend.nutrition.entity.MealItem;
import com.anafitlab.backend.nutrition.entity.MealItemIngredient;
import com.anafitlab.backend.nutrition.entity.MealPlanDay;
import com.anafitlab.backend.nutrition.entity.Recipe;
import com.anafitlab.backend.nutrition.entity.RecipeIngredient;

/** Snapshots the nutrient values of meal items and sums them; totals are never stored. */
@Component
public class MealPlanCalculator {

	private static final BigDecimal ZERO = BigDecimal.ZERO.setScale(1);

	/** Zero with the scale of stored values, so empty totals read 0.0 like the others. */
	static final Nutrients NONE = new Nutrients(ZERO, ZERO, ZERO, ZERO, ZERO);

	/** A FOOD item: its grams and the food's values for them. */
	public void snapshotFood(MealItem item, Food food, BigDecimal grams) {
		item.setFoodId(food.getId());
		item.setQuantityG(grams);
		apply(item, NutritionMath.forFood(food, grams));
	}

	/**
	 * A RECIPE item: rebuilds its ingredients from the recipe's, scaled by servings / recipe servings and rounded to
	 * 1 decimal, and sets the item's values to their sum (not rounded again).
	 */
	public void snapshotRecipe(MealItem item, Recipe recipe, Map<UUID, Food> ingredientFoods, BigDecimal servings) {
		item.setRecipeId(recipe.getId());
		item.setServings(servings);
		item.getIngredients().clear();
		BigDecimal recipeServings = BigDecimal.valueOf(recipe.getServings());
		Nutrients sum = NONE;
		int position = 1;
		for (RecipeIngredient source : recipe.getIngredients()) {
			Food food = ingredientFoods.get(source.getFoodId());
			if (food == null) {
				throw new IllegalStateException("Ingredient food not loaded: " + source.getFoodId());
			}
			BigDecimal grams = source.getQuantityG().multiply(servings).divide(recipeServings, 1, RoundingMode.HALF_UP);
			MealItemIngredient ingredient = new MealItemIngredient();
			ingredient.setMealItem(item);
			ingredient.setSourceRecipeIngredientId(source.getId());
			ingredient.setPosition(position++);
			snapshotIngredient(ingredient, food, grams);
			item.getIngredients().add(ingredient);
			sum = sum.plus(values(ingredient));
		}
		apply(item, sum);
	}

	/** An ingredient: its food, its grams and the food's values for them. */
	public void snapshotIngredient(MealItemIngredient ingredient, Food food, BigDecimal grams) {
		Nutrients values = NutritionMath.forFood(food, grams);
		ingredient.setFoodId(food.getId());
		ingredient.setQuantityG(grams);
		ingredient.setKcal(values.kcal());
		ingredient.setProteinG(values.protein());
		ingredient.setCarbsG(values.carbs());
		ingredient.setFatG(values.fat());
		ingredient.setFibreG(values.fibre());
	}

	/** A RECIPE item: sets its values to the sum of its non-removed ingredients (not rounded again). */
	public void applyRecipeSum(MealItem item) {
		Nutrients sum = NONE;
		for (MealItemIngredient ingredient : item.getIngredients()) {
			if (!ingredient.getRemoved()) {
				sum = sum.plus(values(ingredient));
			}
		}
		apply(item, sum);
	}

	public static Nutrients values(MealItem item) {
		return new Nutrients(item.getKcal(), item.getProteinG(), item.getCarbsG(), item.getFatG(), item.getFibreG());
	}

	public static Nutrients values(MealItemIngredient i) {
		return new Nutrients(i.getKcal(), i.getProteinG(), i.getCarbsG(), i.getFatG(), i.getFibreG());
	}

	/** The sum of the stored values of the items that are not removed. */
	public static Nutrients totals(Collection<MealItem> items) {
		Nutrients sum = NONE;
		for (MealItem item : items) {
			if (!item.getRemoved()) {
				sum = sum.plus(values(item));
			}
		}
		return sum;
	}

	/** The sum of the day's meal totals. */
	public static Nutrients dayTotals(MealPlanDay day) {
		Nutrients sum = NONE;
		for (Meal meal : day.getMeals()) {
			sum = sum.plus(totals(meal.getItems()));
		}
		return sum;
	}

	private static void apply(MealItem item, Nutrients n) {
		item.setKcal(n.kcal());
		item.setProteinG(n.protein());
		item.setCarbsG(n.carbs());
		item.setFatG(n.fat());
		item.setFibreG(n.fibre());
	}

}
