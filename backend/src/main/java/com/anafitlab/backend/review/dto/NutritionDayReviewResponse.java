package com.anafitlab.backend.review.dto;

import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;

import com.anafitlab.backend.profile.dto.AuthorResponse;
import com.anafitlab.backend.review.entity.NutritionDayReview;
import com.anafitlab.backend.review.entity.NutritionVerdict;

public record NutritionDayReviewResponse(UUID id, LocalDate day, NutritionVerdict verdict, String message,
		AuthorResponse coach, Instant createdAt, Instant updatedAt, boolean canEdit) {

	public static NutritionDayReviewResponse from(NutritionDayReview review, AuthorResponse coach, boolean canEdit) {
		return new NutritionDayReviewResponse(review.getId(), review.getDay(), review.getVerdict(), review.getMessage(),
				coach, review.getCreatedAt(), review.getUpdatedAt(), canEdit);
	}

}
