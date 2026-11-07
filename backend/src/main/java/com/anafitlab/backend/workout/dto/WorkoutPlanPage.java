package com.anafitlab.backend.workout.dto;

import java.util.List;

public record WorkoutPlanPage(List<WorkoutPlanSummary> items, int page, int size, long totalItems, int totalPages) {
}
