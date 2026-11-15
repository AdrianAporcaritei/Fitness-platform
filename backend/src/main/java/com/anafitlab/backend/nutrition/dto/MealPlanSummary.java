package com.anafitlab.backend.nutrition.dto;

import java.time.Instant;
import java.util.UUID;

import com.anafitlab.backend.nutrition.repository.MealPlanListQuery;

public record MealPlanSummary(UUID id, String name, String description, int cycleDays, Instant updatedAt) {

	public static MealPlanSummary of(MealPlanListQuery.Row r) {
		return new MealPlanSummary(r.id(), r.name(), r.description(), r.cycleDays(), r.updatedAt());
	}

}
