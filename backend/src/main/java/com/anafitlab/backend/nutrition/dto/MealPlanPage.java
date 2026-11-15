package com.anafitlab.backend.nutrition.dto;

import java.util.List;

public record MealPlanPage(List<MealPlanSummary> items, int page, int size, long totalItems, int totalPages) {
}
