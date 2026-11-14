package com.anafitlab.backend.nutrition.dto;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

import com.anafitlab.backend.nutrition.entity.Food;
import com.anafitlab.backend.nutrition.repository.FoodListQuery;

public record FoodResponse(UUID id, String name, BigDecimal kcal100g, BigDecimal protein100g, BigDecimal carbs100g,
		BigDecimal fat100g, BigDecimal fibre100g, String portionName, BigDecimal portionG, FoodOwner owner,
		Instant createdAt, Instant updatedAt) {

	public static FoodResponse of(Food food, FoodOwner owner) {
		return new FoodResponse(food.getId(), food.getName(), food.getKcal100g(), food.getProtein100g(),
				food.getCarbs100g(), food.getFat100g(), food.getFibre100g(), food.getPortionName(),
				food.getPortionG(), owner, food.getCreatedAt(), food.getUpdatedAt());
	}

	public static FoodResponse of(FoodListQuery.Row row, FoodOwner owner) {
		return new FoodResponse(row.id(), row.name(), row.kcal100g(), row.protein100g(), row.carbs100g(),
				row.fat100g(), row.fibre100g(), row.portionName(), row.portionG(), owner, row.createdAt(),
				row.updatedAt());
	}

}
