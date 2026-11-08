package com.anafitlab.backend.workout.dto;

import java.time.LocalDate;
import java.util.UUID;

import com.anafitlab.backend.workout.entity.WorkoutStatus;

public record PlanWorkoutSummary(UUID id, String name, int dayIndex, int exerciseCount, LocalDate scheduledDate,
		WorkoutStatus status, boolean missed, Integer rating) {
}
