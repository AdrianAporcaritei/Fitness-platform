package com.anafitlab.backend.nutrition.dto;

import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;

import com.anafitlab.backend.nutrition.entity.MealPlan;
import com.anafitlab.backend.nutrition.entity.MealPlanStatus;
import com.anafitlab.backend.nutrition.service.ClientDates;

public record ClientMealPlanResponse(UUID id, String name, UUID templateId, int cycleDays, LocalDate startDate,
		LocalDate endDate, int lengthDays, MealPlanStatus status, Instant endedAt, Instant createdAt) {

	public static ClientMealPlanResponse of(MealPlan plan) {
		return new ClientMealPlanResponse(plan.getId(), plan.getName(), plan.getSourceTemplateId(),
				plan.getCycleDays(), plan.getStartDate(), ClientDates.endDate(plan), plan.getLengthDays(),
				plan.getStatus(), plan.getEndedAt(), plan.getCreatedAt());
	}

}
