package com.anafitlab.backend.nutrition.service;

import java.util.Optional;
import java.util.UUID;

import com.anafitlab.backend.nutrition.entity.Food;
import com.anafitlab.backend.nutrition.entity.FoodSource;
import com.anafitlab.backend.nutrition.entity.Recipe;
import com.anafitlab.backend.nutrition.entity.RecipeVisibility;

/** Which foods and recipes a client may log in the diary. The current coach is the coach of an ACTIVE or PAUSED link. */
public final class DiarySources {

	private DiarySources() {
	}

	/** A live library food, one of the client's own, or one of the current coach's. */
	public static boolean allowedFood(UUID clientId, Optional<UUID> currentCoachId, Food food) {
		if (food.getDeletedAt() != null) {
			return false;
		}
		boolean library = food.getSource() == FoodSource.SYSTEM && food.getOwnerId() == null;
		UUID owner = food.getOwnerId();
		return library || clientId.equals(owner) || (owner != null && currentCoachId.filter(owner::equals).isPresent());
	}

	/** A live recipe the current coach shares with clients. */
	public static boolean allowedRecipe(Optional<UUID> currentCoachId, Recipe recipe) {
		UUID owner = recipe.getOwnerId();
		return recipe.getDeletedAt() == null && recipe.getVisibility() == RecipeVisibility.SHARED_WITH_CLIENTS
				&& owner != null && currentCoachId.filter(owner::equals).isPresent();
	}

}
