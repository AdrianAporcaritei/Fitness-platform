package com.anafitlab.backend.nutrition.repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.Collection;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import com.anafitlab.backend.nutrition.dto.NutritionCalculationInputsResponse;
import com.anafitlab.backend.nutrition.dto.NutritionCalculationResponse;
import com.anafitlab.backend.nutrition.service.CalculationResult;
import com.anafitlab.backend.nutrition.service.TargetInputs;
import com.anafitlab.backend.profile.entity.BmrFormula;

import tools.jackson.databind.json.JsonMapper;

/**
 * The {@code calculation} row stored with a calculated target. It has no entity: it is written once, never changed,
 * and removed only by the cascade from its target.
 */
@Repository
public class CalculationRows {

	/** The calculated numbers, stored in {@code macro_split}; they can differ from the saved target. */
	private record MacroSplit(int kcal, int proteinG, int carbsG, int fatG) {
	}

	private final NamedParameterJdbcTemplate jdbc;

	private final JsonMapper json;

	CalculationRows(NamedParameterJdbcTemplate jdbc, JsonMapper json) {
		this.jdbc = jdbc;
		this.json = json;
	}

	public void insert(UUID targetId, BmrFormula formula, TargetInputs inputs, CalculationResult result, Instant at) {
		NutritionCalculationResponse calculation = NutritionCalculationResponse.from(formula, inputs, result);
		MacroSplit split = new MacroSplit(result.kcal(), result.proteinG(), result.carbsG(), result.fatG());
		jdbc.update("""
				INSERT INTO calculation (id, nutrition_target_id, formula, inputs, bmr, tdee, goal_adjustment_kcal,
				                         macro_split, calculated_at)
				VALUES (:id, :targetId, :formula, CAST(:inputs AS jsonb), :bmr, :tdee, :adjustmentKcal,
				        CAST(:macroSplit AS jsonb), :calculatedAt)
				""",
				new MapSqlParameterSource("id", UUID.randomUUID()).addValue("targetId", targetId)
					.addValue("formula", formula.name())
					.addValue("inputs", json.writeValueAsString(calculation.inputs()))
					.addValue("bmr", result.bmr())
					.addValue("tdee", result.tdee())
					.addValue("adjustmentKcal", result.adjustmentKcal())
					.addValue("macroSplit", json.writeValueAsString(split))
					.addValue("calculatedAt", Timestamp.from(at)));
	}

	/** The calculations of these targets, by target id; hand-typed targets are absent. */
	public Map<UUID, NutritionCalculationResponse> byTargetIds(Collection<UUID> targetIds) {
		Map<UUID, NutritionCalculationResponse> found = new HashMap<>();
		if (targetIds.isEmpty()) {
			return found;
		}
		jdbc.query("""
				SELECT nutrition_target_id, formula, inputs::text AS inputs, bmr, tdee, goal_adjustment_kcal,
				       macro_split::text AS macro_split
				FROM calculation
				WHERE nutrition_target_id IN (:ids)
				""", new MapSqlParameterSource("ids", targetIds), rs -> {
			NutritionCalculationInputsResponse inputs = json.readValue(rs.getString("inputs"),
					NutritionCalculationInputsResponse.class);
			MacroSplit split = json.readValue(rs.getString("macro_split"), MacroSplit.class);
			found.put(rs.getObject("nutrition_target_id", UUID.class),
					new NutritionCalculationResponse(BmrFormula.valueOf(rs.getString("formula")), inputs,
							rs.getBigDecimal("bmr"), rs.getBigDecimal("tdee"), rs.getInt("goal_adjustment_kcal"),
							split.kcal(), split.proteinG(), split.carbsG(), split.fatG()));
		});
		return found;
	}

}
