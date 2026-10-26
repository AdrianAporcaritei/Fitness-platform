package com.anafitlab.backend.workout.dto;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record WorkoutResponse(UUID id, String name, String description, List<WorkoutExerciseResponse> exercises,
		Instant createdAt, Instant updatedAt) {

}
