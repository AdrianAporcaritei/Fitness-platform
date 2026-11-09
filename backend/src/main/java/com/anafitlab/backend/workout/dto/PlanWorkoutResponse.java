package com.anafitlab.backend.workout.dto;

import com.anafitlab.backend.workout.entity.WorkoutStatus;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record PlanWorkoutResponse(UUID id, String name, String description, List<WorkoutExerciseResponse> exercises,
		Instant createdAt, Instant updatedAt, UUID planId, String planName, int dayIndex,
		Instant startedAt, Instant completedAt, String clientNotes, Integer perceivedExertion, Integer rating,
		boolean missed, WorkoutStatus status) {
}
