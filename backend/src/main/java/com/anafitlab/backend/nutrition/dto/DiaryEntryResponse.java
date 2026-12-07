package com.anafitlab.backend.nutrition.dto;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

import com.anafitlab.backend.nutrition.entity.DiaryEntryKind;
import com.anafitlab.backend.nutrition.entity.FoodDiaryEntry;
import com.anafitlab.backend.nutrition.entity.MealType;

/** An extra the client logged; editable is false when its source is gone or no longer allowed. */
public record DiaryEntryResponse(UUID id, MealType mealType, DiaryEntryKind kind, UUID foodId, UUID recipeId,
		String name, BigDecimal quantityG, BigDecimal portionCount, BigDecimal servings, NutrientsResponse nutrients,
		boolean editable, Instant loggedAt) {

	public static DiaryEntryResponse of(FoodDiaryEntry e, boolean editable) {
		return new DiaryEntryResponse(e.getId(), e.getMealType(), e.getKind(), e.getFoodId(), e.getRecipeId(),
				e.getName(), e.getQuantityG(), e.getPortionCount(), e.getServings(),
				new NutrientsResponse(e.getKcal(), e.getProteinG(), e.getCarbsG(), e.getFatG(), e.getFibreG()),
				editable, e.getLoggedAt());
	}

}
