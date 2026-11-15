package com.anafitlab.backend.nutrition.repository;

import java.util.UUID;

import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

/** Whether anything still points at a food. The food foreign keys are deferred, so this is checked up front. */
@Repository
public class FoodUsageQuery {

	private final NamedParameterJdbcTemplate jdbc;

	FoodUsageQuery(NamedParameterJdbcTemplate jdbc) {
		this.jdbc = jdbc;
	}

	/** True when a recipe ingredient, a meal item or a meal item ingredient references the food. */
	public boolean isUsed(UUID foodId) {
		return Boolean.TRUE.equals(jdbc.queryForObject("""
				SELECT EXISTS (SELECT 1 FROM recipe_ingredient WHERE food_id = :id)
				    OR EXISTS (SELECT 1 FROM meal_item WHERE food_id = :id)
				    OR EXISTS (SELECT 1 FROM meal_item_ingredient WHERE food_id = :id)
				""", new MapSqlParameterSource("id", foodId), Boolean.class));
	}

}
