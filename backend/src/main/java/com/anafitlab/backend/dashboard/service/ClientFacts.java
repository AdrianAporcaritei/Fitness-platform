package com.anafitlab.backend.dashboard.service;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;

/**
 * What the attention rules need to know about one client. All dates are the client's own.
 *
 * @param plannedDates this coach's PLANNED workout dates in the read window
 * @param eatenByDay eaten kcal, only for days with food logged
 * @param targetsNewestFirst kcal targets, newest validFrom first
 */
public record ClientFacts(LocalDate today, List<LocalDate> plannedDates, Map<LocalDate, BigDecimal> eatenByDay,
		List<TargetFrom> targetsNewestFirst) {

	public record TargetFrom(LocalDate validFrom, int kcal) {
	}

	/** The kcal target in force on the day, or null when none had started yet. */
	public Integer targetOn(LocalDate day) {
		for (TargetFrom target : targetsNewestFirst) {
			if (!target.validFrom().isAfter(day)) {
				return target.kcal();
			}
		}
		return null;
	}
}
