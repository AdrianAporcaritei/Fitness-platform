package com.anafitlab.backend.nutrition;

import static org.assertj.core.api.Assertions.assertThat;

import java.math.BigDecimal;

import org.junit.jupiter.api.Test;

import com.anafitlab.backend.nutrition.entity.Food;
import com.anafitlab.backend.nutrition.service.NutritionMath;
import com.anafitlab.backend.nutrition.service.Nutrients;

class NutritionMathTest {

	private static BigDecimal d(String v) {
		return new BigDecimal(v);
	}

	@Test
	void forAmountRoundsHalfUp() {
		assertThat(NutritionMath.forAmount(d("389"), d("80"))).isEqualByComparingTo("311.2");
		assertThat(NutritionMath.forAmount(d("12.85"), d("100"))).isEqualByComparingTo("12.9");
		assertThat(NutritionMath.forAmount(d("1.25"), d("10"))).isEqualByComparingTo("0.1");
		assertThat(NutritionMath.forAmount(d("389"), d("80")).scale()).isEqualTo(1);
	}

	@Test
	void missingFibreIsZero() {
		assertThat(NutritionMath.forAmount(null, d("100"))).isEqualByComparingTo("0.0");
		Food food = new Food();
		food.setKcal100g(d("100"));
		food.setProtein100g(d("10"));
		food.setCarbs100g(d("20"));
		food.setFat100g(d("5"));
		Nutrients n = NutritionMath.forFood(food, d("50"));
		assertThat(n.kcal()).isEqualByComparingTo("50.0");
		assertThat(n.protein()).isEqualByComparingTo("5.0");
		assertThat(n.carbs()).isEqualByComparingTo("10.0");
		assertThat(n.fat()).isEqualByComparingTo("2.5");
		assertThat(n.fibre()).isEqualByComparingTo("0.0");
	}

	@Test
	void gramsFromPortions() {
		assertThat(NutritionMath.gramsFromPortions(d("50"), d("1.5"))).isEqualByComparingTo("75.0");
		assertThat(NutritionMath.gramsFromPortions(d("33.3"), d("0.25"))).isEqualByComparingTo("8.3");
	}

	@Test
	void perServingDividesAndRounds() {
		Nutrients total = new Nutrients(d("311.2"), d("10"), d("0"), d("0"), d("0"));
		Nutrients per = total.perServing(3);
		assertThat(per.kcal()).isEqualByComparingTo("103.7");
		assertThat(per.kcal().scale()).isEqualTo(1);
		assertThat(per.protein()).isEqualByComparingTo("3.3");
	}

	@Test
	void plusDoesNotRound() {
		Nutrients a = new Nutrients(d("0.04"), d("1"), d("2"), d("3"), d("4"));
		Nutrients b = new Nutrients(d("0.04"), d("1"), d("2"), d("3"), d("4"));
		assertThat(a.plus(b).kcal()).isEqualByComparingTo("0.08");
		assertThat(Nutrients.ZERO.plus(a).kcal()).isEqualByComparingTo("0.04");
	}

	@Test
	void rescale() {
		assertThat(NutritionMath.rescale(d("150"), d("3"), d("2"))).isEqualByComparingTo("225.0");
		assertThat(NutritionMath.rescale(d("33.3"), d("1"), d("3"))).isEqualByComparingTo("11.1");
		assertThat(NutritionMath.rescale(d("33.3"), d("1"), d("3")).scale()).isEqualTo(1);
		assertThat(NutritionMath.rescale(d("10"), d("1"), d("3"))).isEqualByComparingTo("3.3");
		assertThat(NutritionMath.rescale(d("25"), d("1"), d("2"))).isEqualByComparingTo("12.5");
		assertThat(NutritionMath.rescale(d("0.5"), d("0.25"), d("2"))).isEqualByComparingTo("0.1");
	}

}
