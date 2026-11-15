package com.anafitlab.backend.nutrition.dto;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record MealPlanResponse(UUID id, String name, String description, int cycleDays,
		List<MealPlanDayResponse> days, Instant createdAt, Instant updatedAt) {
}
