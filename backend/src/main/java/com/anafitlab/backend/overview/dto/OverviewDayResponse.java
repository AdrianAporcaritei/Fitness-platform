package com.anafitlab.backend.overview.dto;

import java.util.List;

import com.anafitlab.backend.nutrition.dto.DayTargetResponse;
import com.anafitlab.backend.nutrition.dto.NutrientsResponse;

/** The chosen day. target may be null. */
public record OverviewDayResponse(NutrientsResponse eaten, DayTargetResponse target, List<OverviewMealResponse> meals,
		OverviewExtrasResponse extras, List<OverviewWorkoutResponse> workouts, List<OverviewWorkoutResponse> missed) {
}
