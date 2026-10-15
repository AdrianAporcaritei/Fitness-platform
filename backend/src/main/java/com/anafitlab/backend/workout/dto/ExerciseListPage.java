package com.anafitlab.backend.workout.dto;

import java.util.List;

public record ExerciseListPage(List<ExerciseListItem> items, int page, int size, long totalItems, int totalPages) {
}
