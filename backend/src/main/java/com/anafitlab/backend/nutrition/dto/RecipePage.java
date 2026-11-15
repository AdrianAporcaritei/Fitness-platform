package com.anafitlab.backend.nutrition.dto;

import java.util.List;

public record RecipePage(List<RecipeSummary> items, int page, int size, long totalItems, int totalPages) {
}
