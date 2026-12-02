package com.anafitlab.backend.nutrition;

import static org.assertj.core.api.Assertions.assertThat;

import java.math.BigDecimal;
import java.util.List;

import org.junit.jupiter.api.Test;

import com.anafitlab.backend.nutrition.dto.NutrientsResponse;
import com.anafitlab.backend.nutrition.entity.FoodDiaryEntry;
import com.anafitlab.backend.nutrition.service.DiaryTotals;
import com.anafitlab.backend.nutrition.service.Nutrients;

class DiaryTotalsTest {

	private static NutrientsResponse meal(String kcal, String p, String c, String f, String fibre) {
		return new NutrientsResponse(new BigDecimal(kcal), new BigDecimal(p), new BigDecimal(c), new BigDecimal(f),
				new BigDecimal(fibre));
	}

	private static FoodDiaryEntry entry(String kcal, String p, String c, String f, String fibre) {
		FoodDiaryEntry e = new FoodDiaryEntry();
		e.setKcal(new BigDecimal(kcal));
		e.setProteinG(new BigDecimal(p));
		e.setCarbsG(new BigDecimal(c));
		e.setFatG(new BigDecimal(f));
		e.setFibreG(new BigDecimal(fibre));
		return e;
	}

	@Test
	void sumsTickedMealsAndExtras() {
		Nutrients total = DiaryTotals.eaten(
				List.of(meal("300.0", "20.0", "30.0", "10.0", "4.0"), meal("200.5", "10.0", "20.0", "5.0", "1.0")),
				List.of(entry("100.0", "5.0", "10.0", "2.5", "0.5")));
		assertThat(total).isEqualTo(new Nutrients(new BigDecimal("600.5"), new BigDecimal("35.0"),
				new BigDecimal("60.0"), new BigDecimal("17.5"), new BigDecimal("5.5")));
	}

	@Test
	void untickedMealsIgnored() {
		// Only the ticked meals are passed in; with none, the extras are the whole total.
		Nutrients total = DiaryTotals.eaten(List.of(), List.of(entry("100.0", "5.0", "10.0", "2.5", "0.5")));
		assertThat(total.kcal()).isEqualByComparingTo("100.0");
		assertThat(total.protein()).isEqualByComparingTo("5.0");
	}

	@Test
	void noPlanOnlyExtras() {
		Nutrients total = DiaryTotals.eaten(List.of(),
				List.of(entry("100.0", "5.0", "10.0", "2.5", "0.5"), entry("50.0", "1.0", "2.0", "0.5", "0.0")));
		assertThat(total.kcal()).isEqualByComparingTo("150.0");
		assertThat(total.fat()).isEqualByComparingTo("3.0");
		assertThat(DiaryTotals.eaten(List.of(), List.of()).kcal()).isEqualByComparingTo("0.0");
	}

	@Test
	void roundsHalfUpToOneDecimal() {
		Nutrients total = DiaryTotals.eaten(List.of(meal("100.04", "0.05", "0.15", "0.25", "0.35")), List.of());
		assertThat(total.kcal()).isEqualTo(new BigDecimal("100.0"));
		assertThat(total.protein()).isEqualTo(new BigDecimal("0.1"));
		assertThat(total.carbs()).isEqualTo(new BigDecimal("0.2"));
		assertThat(total.fat()).isEqualTo(new BigDecimal("0.3"));
		assertThat(total.fibre()).isEqualTo(new BigDecimal("0.4"));
	}

}
