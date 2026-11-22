package com.anafitlab.backend.nutrition.dto;

import java.math.BigDecimal;

import com.anafitlab.backend.nutrition.service.CalculationInput;
import com.anafitlab.backend.nutrition.service.CalculationResult;
import com.anafitlab.backend.nutrition.service.TargetInputs;
import com.anafitlab.backend.profile.entity.BmrFormula;

public record NutritionCalculationResponse(BmrFormula formula, NutritionCalculationInputsResponse inputs,
		BigDecimal bmr, BigDecimal tdee, int adjustmentKcal, int kcal, int proteinG, int carbsG, int fatG) {

	public static NutritionCalculationResponse from(BmrFormula formula, TargetInputs inputs, CalculationResult result) {
		CalculationInput in = inputs.input();
		return new NutritionCalculationResponse(formula,
				new NutritionCalculationInputsResponse(in.weightKg(), inputs.weightMeasuredOn(), in.heightCm(),
						in.ageYears(), in.sex(), in.activity(), in.bodyFatPct(), inputs.bodyFatMeasuredOn(),
						in.adjustmentPct(), in.proteinGPerKg(), in.fatGPerKg()),
				result.bmr(), result.tdee(), result.adjustmentKcal(), result.kcal(), result.proteinG(),
				result.carbsG(), result.fatG());
	}

}
