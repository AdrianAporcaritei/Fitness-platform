package com.anafitlab.backend.nutrition.service;

import java.math.BigDecimal;
import java.math.RoundingMode;

import com.anafitlab.backend.common.error.FieldValidationException;
import com.anafitlab.backend.profile.entity.ActivityLevel;
import com.anafitlab.backend.profile.entity.BmrFormula;
import com.anafitlab.backend.profile.entity.Sex;

/**
 * BMR / TDEE / macro targets (spec §4). Pure maths in {@link BigDecimal}; values are rounded HALF_UP only at the six
 * points of spec §4: BMR and TDEE to 1 decimal, adjustment kcal, kcal and grams to whole numbers.
 */
public final class NutritionCalculator {

	private static final BigDecimal HUNDRED = BigDecimal.valueOf(100);
	private static final BigDecimal FOUR = BigDecimal.valueOf(4);
	private static final BigDecimal NINE = BigDecimal.valueOf(9);

	private NutritionCalculator() {
	}

	public static CalculationResult calculate(CalculationInput in) {
		BigDecimal bmr = bmr(in.formula(), in.sex(), in.ageYears(), in.weightKg(), in.heightCm(), in.bodyFatPct());
		BigDecimal tdee = bmr.multiply(activityFactor(in.activity())).setScale(1, RoundingMode.HALF_UP);
		int adjustmentKcal = whole(tdee.multiply(BigDecimal.valueOf(in.adjustmentPct())).divide(HUNDRED));
		int kcal = whole(tdee) + adjustmentKcal;
		int proteinG = whole(in.proteinGPerKg().multiply(in.weightKg()));
		int fatG = whole(in.fatGPerKg().multiply(in.weightKg()));
		BigDecimal carbKcal = BigDecimal.valueOf(kcal)
				.subtract(FOUR.multiply(BigDecimal.valueOf(proteinG)))
				.subtract(NINE.multiply(BigDecimal.valueOf(fatG)));
		int carbsG = carbKcal.divide(FOUR, 0, RoundingMode.HALF_UP).intValueExact();
		if (carbsG < 0) {
			throw FieldValidationException.of("kcal", "MACROS_EXCEED_KCAL");
		}
		return new CalculationResult(bmr, tdee, adjustmentKcal, kcal, proteinG, carbsG, fatG);
	}

	/**
	 * BMR in kcal/day, 1 decimal HALF_UP. {@code bf} (body fat %) must be non-null for KATCH_MCARDLE and CUNNINGHAM
	 * and is ignored by the other formulas.
	 */
	public static BigDecimal bmr(BmrFormula f, Sex s, int age, BigDecimal w, BigDecimal h, BigDecimal bf) {
		boolean male = s == Sex.MALE;
		BigDecimal a = BigDecimal.valueOf(age);
		BigDecimal raw = switch (f) {
			// Mifflin MD, St Jeor ST et al. Am J Clin Nutr 1990;51:241-7.
			case MIFFLIN_ST_JEOR -> d("10").multiply(w).add(d("6.25").multiply(h)).subtract(d("5").multiply(a))
					.add(male ? d("5") : d("-161"));
			// Harris JA, Benedict FG. A Biometric Study of Basal Metabolism in Man. Carnegie Institution, 1919.
			case HARRIS_BENEDICT_ORIGINAL -> male
					? linear(d("66.473"), d("13.7516"), w, d("5.0033"), h, d("6.755"), a)
					: linear(d("655.0955"), d("9.5634"), w, d("1.8496"), h, d("4.6756"), a);
			// Roza AM, Shizgal HM. Am J Clin Nutr 1984;40:168-82.
			case HARRIS_BENEDICT_REVISED -> male
					? linear(d("88.362"), d("13.397"), w, d("4.799"), h, d("5.677"), a)
					: linear(d("447.593"), d("9.247"), w, d("3.098"), h, d("4.330"), a);
			// Katch-McArdle (McArdle, Katch & Katch, Exercise Physiology): 370 + 21.6 * LBM.
			case KATCH_MCARDLE -> d("370").add(d("21.6").multiply(leanMass(f, w, bf)));
			// Cunningham JJ. Am J Clin Nutr 1980;33:2372-4: 500 + 22 * LBM.
			case CUNNINGHAM -> d("500").add(d("22").multiply(leanMass(f, w, bf)));
			// Schofield WN. Hum Nutr Clin Nutr 1985;39 Suppl 1:5-41 (WHO/FAO/UNU 1985), weight-only, kcal/day.
			case SCHOFIELD -> male ? schofieldMale(age, w) : schofieldFemale(age, w);
			// Henry CJK. Public Health Nutr 2005;8(7A):1133-52 (Oxford equations), weight-only, kcal/day.
			case OXFORD -> male ? oxfordMale(age, w) : oxfordFemale(age, w);
		};
		return raw.setScale(1, RoundingMode.HALF_UP);
	}

	public static BigDecimal activityFactor(ActivityLevel a) {
		return switch (a) {
			case SEDENTARY -> d("1.2");
			case LIGHT -> d("1.375");
			case MODERATE -> d("1.55");
			case ACTIVE -> d("1.725");
			case VERY_ACTIVE -> d("1.9");
		};
	}

	/** Age bands 10-17, 18-29, 30-59, 60+. Client ages are 14-100, so the first band covers anything below 18. */
	private static BigDecimal schofieldMale(int age, BigDecimal w) {
		if (age < 18) {
			return weightOnly(d("17.686"), w, d("658.2"));
		}
		if (age < 30) {
			return weightOnly(d("15.057"), w, d("692.2"));
		}
		if (age < 60) {
			return weightOnly(d("11.472"), w, d("873.1"));
		}
		return weightOnly(d("11.711"), w, d("587.7"));
	}

	private static BigDecimal schofieldFemale(int age, BigDecimal w) {
		if (age < 18) {
			return weightOnly(d("13.384"), w, d("692.6"));
		}
		if (age < 30) {
			return weightOnly(d("14.818"), w, d("486.6"));
		}
		if (age < 60) {
			return weightOnly(d("8.126"), w, d("845.6"));
		}
		return weightOnly(d("9.082"), w, d("658.5"));
	}

	/** Age bands 10-17, 18-29, 30-59, 60-69, 70+. */
	private static BigDecimal oxfordMale(int age, BigDecimal w) {
		if (age < 18) {
			return weightOnly(d("18.4"), w, d("581"));
		}
		if (age < 30) {
			return weightOnly(d("16.0"), w, d("545"));
		}
		if (age < 60) {
			return weightOnly(d("14.2"), w, d("593"));
		}
		if (age < 70) {
			return weightOnly(d("13.0"), w, d("567"));
		}
		return weightOnly(d("13.7"), w, d("481"));
	}

	private static BigDecimal oxfordFemale(int age, BigDecimal w) {
		if (age < 18) {
			return weightOnly(d("11.1"), w, d("761"));
		}
		if (age < 30) {
			return weightOnly(d("13.1"), w, d("558"));
		}
		if (age < 60) {
			return weightOnly(d("9.74"), w, d("694"));
		}
		if (age < 70) {
			return weightOnly(d("10.2"), w, d("572"));
		}
		return weightOnly(d("10.0"), w, d("577"));
	}

	/** base + kw*W + kh*H - ka*A. */
	private static BigDecimal linear(BigDecimal base, BigDecimal kw, BigDecimal w, BigDecimal kh, BigDecimal h,
			BigDecimal ka, BigDecimal a) {
		return base.add(kw.multiply(w)).add(kh.multiply(h)).subtract(ka.multiply(a));
	}

	private static BigDecimal weightOnly(BigDecimal kw, BigDecimal w, BigDecimal base) {
		return kw.multiply(w).add(base);
	}

	/** LBM = W * (1 - BF/100). */
	private static BigDecimal leanMass(BmrFormula f, BigDecimal w, BigDecimal bf) {
		if (bf == null) {
			throw new IllegalArgumentException(f + " needs body fat %");
		}
		return w.multiply(BigDecimal.ONE.subtract(bf.divide(HUNDRED)));
	}

	private static int whole(BigDecimal v) {
		return v.setScale(0, RoundingMode.HALF_UP).intValueExact();
	}

	private static BigDecimal d(String v) {
		return new BigDecimal(v);
	}
}
