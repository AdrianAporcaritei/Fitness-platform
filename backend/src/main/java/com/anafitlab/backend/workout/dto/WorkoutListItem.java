package com.anafitlab.backend.workout.dto;

import java.time.Instant;
import java.util.UUID;

public record WorkoutListItem(UUID id, String name, int exerciseCount, Instant updatedAt) {
}
