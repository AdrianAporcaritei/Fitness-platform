package com.anafitlab.backend.nutrition.service;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.util.List;

import com.anafitlab.backend.nutrition.dto.NutrientsResponse;
import com.anafitlab.backend.nutrition.entity.FoodDiaryEntry;

/** What a client ate on a day: the ticked plan meals plus the extras, rounded HALF_UP to one decimal. */
public final class DiaryTotals {

	private DiaryTotals() {
	}

	/**
	 * @param tickedMealTotals the totals of the meals that carry an {@code eatenAt} (already the sum of the items that
	 *        are not removed)
	 * @param extras the entries logged outside the plan
	 */
	public static Nutrients eaten(List<NutrientsResponse> tickedMealTotals, List<FoodDiaryEntry> extras) {
		Nutrients sum = Nutrients.ZERO;
		for (NutrientsResponse t : tickedMealTotals) {
			sum = sum.plus(new Nutrients(t.kcal(), t.proteinG(), t.carbsG(), t.fatG(), t.fibreG()));
		}
		for (FoodDiaryEntry e : extras) {
			sum = sum.plus(new Nutrients(e.getKcal(), e.getProteinG(), e.getCarbsG(), e.getFatG(), e.getFibreG()));
		}
		return round(sum);
	}

	/** Each value to one decimal, HALF_UP. */
	public static Nutrients round(Nutrients n) {
		return new Nutrients(scale(n.kcal()), scale(n.protein()), scale(n.carbs()), scale(n.fat()), scale(n.fibre()));
	}

	private static BigDecimal scale(BigDecimal value) {
		return value.setScale(1, RoundingMode.HALF_UP);
	}

}
