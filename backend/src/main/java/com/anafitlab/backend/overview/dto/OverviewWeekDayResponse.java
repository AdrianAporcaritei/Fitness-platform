package com.anafitlab.backend.overview.dto;

import java.math.BigDecimal;
import java.time.LocalDate;

/** eatenKcal is null after the client's today; targetKcal is null without a target. */
public record OverviewWeekDayResponse(LocalDate date, BigDecimal eatenKcal, Integer targetKcal,
		boolean workoutCompleted) {
}
