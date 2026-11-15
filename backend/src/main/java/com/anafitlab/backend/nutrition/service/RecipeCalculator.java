package com.anafitlab.backend.nutrition.service;

import java.math.BigDecimal;
import java.util.LinkedHashSet;
import java.util.Set;

import org.springframework.stereotype.Component;

import com.anafitlab.backend.nutrition.entity.Food;
import com.anafitlab.backend.nutrition.entity.Recipe;
import com.anafitlab.backend.nutrition.entity.RecipeIngredient;
import com.anafitlab.backend.nutrition.repository.RecipeIngredientRepository;

/**
 * Fills the stored nutrient values of recipe ingredients and recipes.
 *
 * <p>
 * Note for later migrations: changing a library food's values in SQL must also recalculate the recipes that
 * use it; only {@code FoodService.update} does that in code.
 */
@Component
public class RecipeCalculator {

	private final RecipeIngredientRepository ingredients;

	RecipeCalculator(RecipeIngredientRepository ingredients) {
		this.ingredients = ingredients;
	}

	/**
	 * Recalculates every ingredient that uses the food (deleted recipes included) and the totals of their recipes.
	 * An ingredient entered in portions keeps its grams, and loses its portion count, when the food's portion
	 * changed or was removed.
	 */
	public void foodChanged(Food food, BigDecimal previousPortionG) {
		boolean portionChanged = previousPortionG == null ? food.getPortionG() != null
				: food.getPortionG() == null || previousPortionG.compareTo(food.getPortionG()) != 0;
		Set<Recipe> affected = new LinkedHashSet<>();
		for (RecipeIngredient i : ingredients.findByFoodId(food.getId())) {
			if (portionChanged && i.getPortionCount() != null) {
				i.setPortionCount(null);
			}
			applyValues(i, food);
			affected.add(i.getRecipe());
		}
		affected.forEach(this::applyTotals);
	}

	/** Sets the five values of the ingredient from its grams and the food's per-100 g values. */
	public void applyValues(RecipeIngredient ingredient, Food food) {
		Nutrients n = NutritionMath.forFood(food, ingredient.getQuantityG());
		ingredient.setKcal(n.kcal());
		ingredient.setProteinG(n.protein());
		ingredient.setCarbsG(n.carbs());
		ingredient.setFatG(n.fat());
		ingredient.setFibreG(n.fibre());
	}

	/** Sets the recipe's per-serving values from its ingredients' stored values. */
	public void applyTotals(Recipe recipe) {
		Nutrients sum = Nutrients.ZERO;
		for (RecipeIngredient i : recipe.getIngredients()) {
			sum = sum.plus(new Nutrients(i.getKcal(), i.getProteinG(), i.getCarbsG(), i.getFatG(), i.getFibreG()));
		}
		Nutrients perServing = sum.perServing(recipe.getServings());
		recipe.setKcal(perServing.kcal());
		recipe.setProteinG(perServing.protein());
		recipe.setCarbsG(perServing.carbs());
		recipe.setFatG(perServing.fat());
		recipe.setFibreG(perServing.fibre());
	}

}
