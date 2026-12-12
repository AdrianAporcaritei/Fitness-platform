package com.anafitlab.backend.overview.dto;

import java.time.LocalDate;

import com.anafitlab.backend.workout.dto.ClientWorkoutSummary;

/** One day and its week at a glance. inProgress and weight may be null. */
public record ClientOverviewResponse(LocalDate date, LocalDate today, LocalDate weekStart, boolean canAct,
		ClientWorkoutSummary inProgress, OverviewDayResponse day, OverviewWeekResponse week,
		OverviewWeightResponse weight) {
}
