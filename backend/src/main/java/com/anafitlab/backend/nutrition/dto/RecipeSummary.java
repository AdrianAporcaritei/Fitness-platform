package com.anafitlab.backend.nutrition.dto;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

import com.anafitlab.backend.nutrition.entity.RecipeVisibility;
import com.anafitlab.backend.nutrition.repository.RecipeListQuery;

public record RecipeSummary(UUID id, String title, int servings, RecipeVisibility visibility, BigDecimal kcal,
		BigDecimal proteinG, BigDecimal carbsG, BigDecimal fatG, BigDecimal fibreG, Instant updatedAt) {

	public static RecipeSummary of(RecipeListQuery.Row r) {
		return new RecipeSummary(r.id(), r.title(), r.servings(), r.visibility(), r.kcal(), r.proteinG(),
				r.carbsG(), r.fatG(), r.fibreG(), r.updatedAt());
	}

}
