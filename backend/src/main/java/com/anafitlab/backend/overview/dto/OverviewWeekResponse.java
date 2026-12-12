package com.anafitlab.backend.overview.dto;

import java.util.List;

/** days has 7 items, Monday to Sunday. next may be null. */
public record OverviewWeekResponse(List<OverviewWeekDayResponse> days, int workoutsCompleted, int workoutsScheduled,
		OverviewNextWorkoutResponse next) {
}
