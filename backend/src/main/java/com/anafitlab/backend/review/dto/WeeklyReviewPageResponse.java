package com.anafitlab.backend.review.dto;

import java.time.LocalDate;
import java.util.List;

/** {@code firstWeekStart} is null when the client has no current relationship. */
public record WeeklyReviewPageResponse(List<WeeklyReviewResponse> items, int page, int size, long totalItems,
		int totalPages, LocalDate currentWeekStart, LocalDate firstWeekStart) {

}
