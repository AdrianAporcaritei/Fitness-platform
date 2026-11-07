package com.anafitlab.backend.workout.dto;

import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;

import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.workout.entity.WorkoutPlanStatus;

public record WorkoutPlanSummary(UUID id, String name, String description, int weeks, int workoutCount,
		Instant updatedAt, UUID clientId, String clientFirstName, String clientLastName, LocalDate startDate,
		LocalDate endDate, WorkoutPlanStatus status, UUID sourceTemplateId, RelationshipStatus relationshipStatus) {
}
