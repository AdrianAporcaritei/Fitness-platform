package com.anafitlab.backend.nutrition.dto;

import java.math.BigDecimal;

import com.anafitlab.backend.nutrition.entity.NutritionTarget;

/** The nutrition target in force on a meal day. */
public record DayTargetResponse(int kcal, BigDecimal proteinG, BigDecimal carbsG, BigDecimal fatG) {

	public static DayTargetResponse from(NutritionTarget target) {
		return new DayTargetResponse(target.getKcal(), target.getProteinG(), target.getCarbsG(), target.getFatG());
	}

}
