package com.anafitlab.backend.workout.dto;

import java.util.UUID;

public record PlanWorkoutSummary(UUID id, String name, int dayIndex, int exerciseCount) {
}
