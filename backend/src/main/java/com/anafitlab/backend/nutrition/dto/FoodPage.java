package com.anafitlab.backend.nutrition.dto;

import java.util.List;

public record FoodPage(List<FoodResponse> items, int page, int size, long totalItems, int totalPages) {
}
