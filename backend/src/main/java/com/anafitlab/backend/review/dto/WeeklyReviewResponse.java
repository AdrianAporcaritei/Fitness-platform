package com.anafitlab.backend.review.dto;

import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;

import com.anafitlab.backend.profile.dto.AuthorResponse;
import com.anafitlab.backend.review.entity.WeeklyReview;

public record WeeklyReviewResponse(UUID id, LocalDate weekStart, int rating, String message, AuthorResponse coach,
		Instant createdAt, Instant updatedAt, boolean canEdit) {

	public static WeeklyReviewResponse from(WeeklyReview review, AuthorResponse coach, boolean canEdit) {
		return new WeeklyReviewResponse(review.getId(), review.getWeekStart(), review.getRating(), review.getMessage(),
				coach, review.getCreatedAt(), review.getUpdatedAt(), canEdit);
	}

}
