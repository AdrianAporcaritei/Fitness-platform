package com.anafitlab.backend.nutrition;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.math.BigDecimal;
import java.math.RoundingMode;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;

import com.anafitlab.backend.common.error.FieldValidationException;
import com.anafitlab.backend.nutrition.service.CalculationInput;
import com.anafitlab.backend.nutrition.service.CalculationResult;
import com.anafitlab.backend.nutrition.service.NutritionCalculator;
import com.anafitlab.backend.profile.entity.ActivityLevel;
import com.anafitlab.backend.profile.entity.BmrFormula;
import com.anafitlab.backend.profile.entity.Sex;

/**
 * Reference subjects: male 80 kg, 180 cm, 30 y, 20 % BF (LBM 64); female 60 kg, 165 cm, 25 y, 25 % BF (LBM 45).
 * Worked examples (spec §4 coefficients):
 * - Mifflin-St Jeor 1990: male 800 + 1125 - 150 + 5 = 1780.0; female 600 + 1031.25 - 125 - 161 = 1345.25 -> 1345.3.
 * - Harris-Benedict 1919: male 66.473 + 1100.128 + 900.594 - 202.65 = 1864.545 -> 1864.5;
 *   female 655.0955 + 573.804 + 305.184 - 116.89 = 1417.1935 -> 1417.2.
 * - Roza & Shizgal 1984: male 88.362 + 1071.76 + 863.82 - 170.31 = 1853.632 -> 1853.6;
 *   female 447.593 + 554.82 + 511.17 - 108.25 = 1405.333 -> 1405.3.
 * - Katch-McArdle: 370 + 21.6 * 64 = 1752.4; 370 + 21.6 * 45 = 1342.0.
 * - Cunningham 1980: 500 + 22 * 64 = 1908.0; 500 + 22 * 45 = 1490.0.
 * - Schofield 1985: male 30-59 11.472 * 80 + 873.1 = 1790.86 -> 1790.9; female 18-29 14.818 * 60 + 486.6 = 1375.68 -> 1375.7.
 * - Henry 2005 (Oxford): male 30-59 14.2 * 80 + 593 = 1729.0; female 18-29 13.1 * 60 + 558 = 1344.0.
 */
class NutritionCalculatorTest {

	private static final BigDecimal MALE_W = d("80");
	private static final BigDecimal MALE_H = d("180");
	private static final BigDecimal MALE_BF = d("20");
	private static final BigDecimal FEMALE_W = d("60");
	private static final BigDecimal FEMALE_H = d("165");
	private static final BigDecimal FEMALE_BF = d("25");

	private static BigDecimal d(String v) {
		return new BigDecimal(v);
	}

	private static BigDecimal male(BmrFormula f) {
		return NutritionCalculator.bmr(f, Sex.MALE, 30, MALE_W, MALE_H, MALE_BF);
	}

	private static BigDecimal female(BmrFormula f) {
		return NutritionCalculator.bmr(f, Sex.FEMALE, 25, FEMALE_W, FEMALE_H, FEMALE_BF);
	}

	@ParameterizedTest
	@CsvSource({
			"MIFFLIN_ST_JEOR, 1780.0, 1345.3",
			"HARRIS_BENEDICT_ORIGINAL, 1864.5, 1417.2",
			"HARRIS_BENEDICT_REVISED, 1853.6, 1405.3",
			"KATCH_MCARDLE, 1752.4, 1342.0",
			"CUNNINGHAM, 1908.0, 1490.0",
			"SCHOFIELD, 1790.9, 1375.7",
			"OXFORD, 1729.0, 1344.0"
	})
	void bmrForReferenceSubjects(BmrFormula formula, String maleBmr, String femaleBmr) {
		assertThat(male(formula)).isEqualByComparingTo(maleBmr);
		assertThat(male(formula).scale()).isEqualTo(1);
		assertThat(female(formula)).isEqualByComparingTo(femaleBmr);
		assertThat(female(formula).scale()).isEqualTo(1);
	}

	@Test
	void leanMassFormulasNeedBodyFat() {
		assertThatThrownBy(() -> NutritionCalculator.bmr(BmrFormula.KATCH_MCARDLE, Sex.MALE, 30, MALE_W, MALE_H, null))
				.isInstanceOf(IllegalArgumentException.class);
		assertThatThrownBy(() -> NutritionCalculator.bmr(BmrFormula.CUNNINGHAM, Sex.FEMALE, 25, FEMALE_W, FEMALE_H, null))
				.isInstanceOf(IllegalArgumentException.class);
		// Formulas that don't use body fat ignore a missing value.
		assertThat(NutritionCalculator.bmr(BmrFormula.MIFFLIN_ST_JEOR, Sex.MALE, 30, MALE_W, MALE_H, null))
				.isEqualByComparingTo("1780.0");
	}

	/** Each row: age, then the a / b of the band that age must pick (BMR = a*W + b, W = 70). */
	@ParameterizedTest
	@CsvSource({
			// Schofield 1985, men
			"SCHOFIELD, MALE, 17, 17.686, 658.2",
			"SCHOFIELD, MALE, 18, 15.057, 692.2",
			"SCHOFIELD, MALE, 29, 15.057, 692.2",
			"SCHOFIELD, MALE, 30, 11.472, 873.1",
			"SCHOFIELD, MALE, 59, 11.472, 873.1",
			"SCHOFIELD, MALE, 60, 11.711, 587.7",
			// Schofield 1985, women
			"SCHOFIELD, FEMALE, 17, 13.384, 692.6",
			"SCHOFIELD, FEMALE, 18, 14.818, 486.6",
			"SCHOFIELD, FEMALE, 29, 14.818, 486.6",
			"SCHOFIELD, FEMALE, 30, 8.126, 845.6",
			"SCHOFIELD, FEMALE, 59, 8.126, 845.6",
			"SCHOFIELD, FEMALE, 60, 9.082, 658.5",
			// Henry 2005 (Oxford), men
			"OXFORD, MALE, 17, 18.4, 581",
			"OXFORD, MALE, 18, 16.0, 545",
			"OXFORD, MALE, 29, 16.0, 545",
			"OXFORD, MALE, 30, 14.2, 593",
			"OXFORD, MALE, 59, 14.2, 593",
			"OXFORD, MALE, 60, 13.0, 567",
			"OXFORD, MALE, 69, 13.0, 567",
			"OXFORD, MALE, 70, 13.7, 481",
			// Henry 2005 (Oxford), women
			"OXFORD, FEMALE, 17, 11.1, 761",
			"OXFORD, FEMALE, 18, 13.1, 558",
			"OXFORD, FEMALE, 29, 13.1, 558",
			"OXFORD, FEMALE, 30, 9.74, 694",
			"OXFORD, FEMALE, 59, 9.74, 694",
			"OXFORD, FEMALE, 60, 10.2, 572",
			"OXFORD, FEMALE, 69, 10.2, 572",
			"OXFORD, FEMALE, 70, 10.0, 577"
	})
	void ageBandEdges(BmrFormula formula, Sex sex, int age, String a, String b) {
		BigDecimal w = d("70");
		BigDecimal expected = d(a).multiply(w).add(d(b)).setScale(1, RoundingMode.HALF_UP);
		assertThat(NutritionCalculator.bmr(formula, sex, age, w, d("170"), null)).isEqualByComparingTo(expected);
	}

	@Test
	void activityFactors() {
		assertThat(NutritionCalculator.activityFactor(ActivityLevel.SEDENTARY)).isEqualByComparingTo("1.2");
		assertThat(NutritionCalculator.activityFactor(ActivityLevel.LIGHT)).isEqualByComparingTo("1.375");
		assertThat(NutritionCalculator.activityFactor(ActivityLevel.MODERATE)).isEqualByComparingTo("1.55");
		assertThat(NutritionCalculator.activityFactor(ActivityLevel.ACTIVE)).isEqualByComparingTo("1.725");
		assertThat(NutritionCalculator.activityFactor(ActivityLevel.VERY_ACTIVE)).isEqualByComparingTo("1.9");
	}

	@Test
	void fullPipeline() {
		CalculationResult r = NutritionCalculator.calculate(new CalculationInput(BmrFormula.MIFFLIN_ST_JEOR, Sex.MALE,
				30, MALE_W, MALE_H, MALE_BF, ActivityLevel.MODERATE, -20, d("1.8"), d("0.8")));
		assertThat(r.bmr()).isEqualByComparingTo("1780.0");
		assertThat(r.tdee()).isEqualByComparingTo("2759.0");
		assertThat(r.tdee().scale()).isEqualTo(1);
		assertThat(r.adjustmentKcal()).isEqualTo(-552); // 2759.0 * -0.20 = -551.8
		assertThat(r.kcal()).isEqualTo(2207);
		assertThat(r.proteinG()).isEqualTo(144);
		assertThat(r.fatG()).isEqualTo(64);
		assertThat(r.carbsG()).isEqualTo(264); // (2207 - 576 - 576) / 4 = 263.75
	}

	@Test
	void positiveAdjustment() {
		CalculationResult r = NutritionCalculator.calculate(new CalculationInput(BmrFormula.MIFFLIN_ST_JEOR, Sex.MALE,
				30, MALE_W, MALE_H, MALE_BF, ActivityLevel.MODERATE, 10, d("1.8"), d("0.8")));
		assertThat(r.adjustmentKcal()).isEqualTo(276); // 275.9
		assertThat(r.kcal()).isEqualTo(3035);
	}

	@Test
	void positiveAdjustmentRoundsHalfUp() {
		// W 69.08: BMR 690.8 + 1125 - 150 + 5 = 1670.8; TDEE 1670.8 * 1.2 = 2004.96 -> 2005.0; +10 % = 200.5 -> 201.
		CalculationResult r = NutritionCalculator.calculate(new CalculationInput(BmrFormula.MIFFLIN_ST_JEOR, Sex.MALE,
				30, d("69.08"), MALE_H, null, ActivityLevel.SEDENTARY, 10, d("1.8"), d("0.8")));
		assertThat(r.bmr()).isEqualByComparingTo("1670.8");
		assertThat(r.tdee()).isEqualByComparingTo("2005.0");
		assertThat(r.adjustmentKcal()).isEqualTo(201);
		assertThat(r.kcal()).isEqualTo(2206);
		assertThat(r.proteinG()).isEqualTo(124); // 124.344
		assertThat(r.fatG()).isEqualTo(55); // 55.264
		assertThat(r.carbsG()).isEqualTo(304); // (2206 - 496 - 495) / 4 = 303.75
	}

	@Test
	void carbsBelowZeroIsFieldError() {
		CalculationInput in = new CalculationInput(BmrFormula.MIFFLIN_ST_JEOR, Sex.FEMALE, 25, FEMALE_W, FEMALE_H,
				FEMALE_BF, ActivityLevel.SEDENTARY, -40, d("4.0"), d("2.0"));
		assertThatThrownBy(() -> NutritionCalculator.calculate(in))
				.isInstanceOfSatisfying(FieldValidationException.class, e -> assertThat(e.errors())
						.containsExactly(new FieldValidationException.FieldViolation("kcal", "MACROS_EXCEED_KCAL")));
	}

	@Test
	void carbsExactlyZeroIsAllowed() {
		// TDEE 1780.0 * 1.2 = 2136.0, kcal 2136; protein 2.4 * 80 = 192 g (768 kcal), fat 1.9 * 80 = 152 g (1368 kcal).
		CalculationResult r = NutritionCalculator.calculate(new CalculationInput(BmrFormula.MIFFLIN_ST_JEOR, Sex.MALE,
				30, MALE_W, MALE_H, MALE_BF, ActivityLevel.SEDENTARY, 0, d("2.4"), d("1.9")));
		assertThat(r.kcal()).isEqualTo(2136);
		assertThat(r.adjustmentKcal()).isZero();
		assertThat(r.proteinG()).isEqualTo(192);
		assertThat(r.fatG()).isEqualTo(152);
		assertThat(r.carbsG()).isZero();
	}
}
