package com.anafitlab.backend.nutrition.service;

import java.util.UUID;

import com.anafitlab.backend.nutrition.entity.Food;
import com.anafitlab.backend.nutrition.entity.FoodSource;

/** Which foods a coach may put into new recipe ingredients and meal items. */
public final class FoodAccess {

	private FoodAccess() {
	}

	/** A live library food ({@code SYSTEM}, no owner) or a live food the caller owns. */
	public static boolean usableBy(UUID callerId, Food food) {
		boolean library = food.getSource() == FoodSource.SYSTEM && food.getOwnerId() == null;
		boolean own = callerId.equals(food.getOwnerId());
		return food.getDeletedAt() == null && (library || own);
	}

}
