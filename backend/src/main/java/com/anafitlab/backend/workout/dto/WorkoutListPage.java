package com.anafitlab.backend.workout.dto;

import java.util.List;

public record WorkoutListPage(List<WorkoutListItem> items, int page, int size, long totalItems, int totalPages) {
}
