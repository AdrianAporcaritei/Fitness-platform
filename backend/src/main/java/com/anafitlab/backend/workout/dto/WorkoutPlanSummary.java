package com.anafitlab.backend.workout.dto;

import java.time.Instant;
import java.util.UUID;

public record WorkoutPlanSummary(UUID id, String name, String description, int weeks, int workoutCount,
		Instant updatedAt) {
}
