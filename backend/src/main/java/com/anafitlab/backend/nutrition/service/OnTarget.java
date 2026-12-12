package com.anafitlab.backend.nutrition.service;

import java.math.BigDecimal;

/** The "on target" rule: within 10 % of the day's kcal target, in exact arithmetic. */
public final class OnTarget {

	private OnTarget() {
	}

	public static boolean within(BigDecimal eatenKcal, int targetKcal) {
		BigDecimal target = BigDecimal.valueOf(targetKcal);
		return eatenKcal.subtract(target).abs().multiply(BigDecimal.TEN).compareTo(target) <= 0;
	}
}
