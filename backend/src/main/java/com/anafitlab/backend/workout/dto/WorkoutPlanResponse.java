package com.anafitlab.backend.workout.dto;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record WorkoutPlanResponse(UUID id, String name, String description, int weeks, Instant createdAt,
		Instant updatedAt, List<PlanWorkoutSummary> workouts) {
}
