package com.anafitlab.backend.nutrition.dto;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import com.anafitlab.backend.nutrition.entity.Recipe;
import com.anafitlab.backend.nutrition.entity.RecipeIngredient;
import com.anafitlab.backend.nutrition.entity.RecipeVisibility;
import com.anafitlab.backend.nutrition.repository.FoodListQuery.FoodRef;

public record RecipeResponse(UUID id, String title, String language, String description, String instructions,
		int servings, Integer prepMinutes, Integer cookMinutes, RecipeVisibility visibility, BigDecimal kcal,
		BigDecimal proteinG, BigDecimal carbsG, BigDecimal fatG, BigDecimal fibreG,
		List<RecipeIngredientResponse> ingredients, Instant createdAt, Instant updatedAt) {

	public static RecipeResponse of(Recipe r, Map<UUID, FoodRef> refs, UUID callerId) {
		List<RecipeIngredientResponse> items = r.getIngredients().stream().map(i -> ingredient(i, refs.get(i.getFoodId()), callerId)).toList();
		return new RecipeResponse(r.getId(), r.getTitle(), r.getLanguage(), r.getDescription(), r.getInstructions(),
				r.getServings(), r.getPrepMinutes(), r.getCookMinutes(), r.getVisibility(), r.getKcal(),
				r.getProteinG(), r.getCarbsG(), r.getFatG(), r.getFibreG(), items, r.getCreatedAt(), r.getUpdatedAt());
	}

	private static RecipeIngredientResponse ingredient(RecipeIngredient i, FoodRef ref, UUID callerId) {
		FoodOwner owner = ref.library() ? FoodOwner.LIBRARY : callerId.equals(ref.ownerId()) ? FoodOwner.OWN : FoodOwner.COACH;
		return new RecipeIngredientResponse(i.getId(), i.getFoodId(), ref.name(), owner, ref.deleted(),
				ref.portionName(), ref.portionG(), i.getQuantityG(), i.getPortionCount(), i.getKcal(), i.getProteinG(),
				i.getCarbsG(), i.getFatG(), i.getFibreG());
	}

}
