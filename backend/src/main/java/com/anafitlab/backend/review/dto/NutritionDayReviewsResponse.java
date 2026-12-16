package com.anafitlab.backend.review.dto;

import java.time.LocalDate;
import java.util.List;

/** Every coach's feedback for {@code date}, oldest first. */
public record NutritionDayReviewsResponse(LocalDate date, List<NutritionDayReviewResponse> items, boolean canWrite) {

}
