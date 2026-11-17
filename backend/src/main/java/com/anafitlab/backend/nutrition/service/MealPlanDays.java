package com.anafitlab.backend.nutrition.service;

import com.anafitlab.backend.nutrition.entity.Meal;
import com.anafitlab.backend.nutrition.entity.MealItem;
import com.anafitlab.backend.nutrition.entity.MealItemIngredient;
import com.anafitlab.backend.nutrition.entity.MealPlanDay;

/** Deep copies of template days, used by duplicating a template or a day and by assigning a template. */
final class MealPlanDays {

	private MealPlanDays() {
	}

	/**
	 * A new, unsaved day at {@code newIndex} with the source's notes, meals, items and ingredients and their stored
	 * values. The caller sets the plan. Rows marked removed are not copied.
	 */
	static MealPlanDay copyDay(MealPlanDay source, int newIndex) {
		MealPlanDay day = new MealPlanDay();
		day.setDayIndex(newIndex);
		day.setNotes(source.getNotes());
		for (Meal m : source.getMeals()) {
			Meal meal = new Meal();
			meal.setDay(day);
			meal.setMealType(m.getMealType());
			meal.setName(m.getName());
			meal.setTimeOfDay(m.getTimeOfDay());
			meal.setPosition(m.getPosition());
			for (MealItem i : m.getItems()) {
				if (!i.getRemoved()) {
					meal.getItems().add(copyItem(i, meal));
				}
			}
			day.getMeals().add(meal);
		}
		return day;
	}

	/**
	 * Prepares a copied day for a client plan: every item and ingredient remembers its current amounts as the planned
	 * ones, and nothing is marked as changed by the client.
	 */
	static void markPlanned(MealPlanDay day) {
		for (Meal meal : day.getMeals()) {
			for (MealItem item : meal.getItems()) {
				item.setOriginalQuantityG(item.getQuantityG());
				item.setOriginalPortionCount(item.getPortionCount());
				item.setOriginalServings(item.getServings());
				item.setAddedByClient(false);
				item.setRemoved(false);
				item.setModifiedBy(null);
				item.setModifiedAt(null);
				for (MealItemIngredient ingredient : item.getIngredients()) {
					ingredient.setOriginalQuantityG(ingredient.getQuantityG());
					ingredient.setAddedByClient(false);
					ingredient.setRemoved(false);
					ingredient.setModifiedBy(null);
					ingredient.setModifiedAt(null);
				}
			}
		}
	}

	private static MealItem copyItem(MealItem i, Meal meal) {
		MealItem item = new MealItem();
		item.setMeal(meal);
		item.setKind(i.getKind());
		item.setPosition(i.getPosition());
		item.setFoodId(i.getFoodId());
		item.setQuantityG(i.getQuantityG());
		item.setPortionCount(i.getPortionCount());
		item.setRecipeId(i.getRecipeId());
		item.setServings(i.getServings());
		item.setKcal(i.getKcal());
		item.setProteinG(i.getProteinG());
		item.setCarbsG(i.getCarbsG());
		item.setFatG(i.getFatG());
		item.setFibreG(i.getFibreG());
		for (MealItemIngredient g : i.getIngredients()) {
			if (g.getRemoved()) {
				continue;
			}
			MealItemIngredient ingredient = new MealItemIngredient();
			ingredient.setMealItem(item);
			ingredient.setFoodId(g.getFoodId());
			ingredient.setSourceRecipeIngredientId(g.getSourceRecipeIngredientId());
			ingredient.setQuantityG(g.getQuantityG());
			ingredient.setPortionCount(g.getPortionCount());
			ingredient.setPosition(g.getPosition());
			ingredient.setKcal(g.getKcal());
			ingredient.setProteinG(g.getProteinG());
			ingredient.setCarbsG(g.getCarbsG());
			ingredient.setFatG(g.getFatG());
			ingredient.setFibreG(g.getFibreG());
			item.getIngredients().add(ingredient);
		}
		return item;
	}

}
