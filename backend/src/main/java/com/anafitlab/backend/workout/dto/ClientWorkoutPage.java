package com.anafitlab.backend.workout.dto;

import java.util.List;

public record ClientWorkoutPage(List<ClientWorkoutSummary> items, int page, int size, long totalItems,
		int totalPages) {

}
