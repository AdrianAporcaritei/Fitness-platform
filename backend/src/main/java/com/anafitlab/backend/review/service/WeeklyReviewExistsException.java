package com.anafitlab.backend.review.service;

import java.util.UUID;

import org.springframework.http.HttpStatus;

import com.anafitlab.backend.common.error.ApiException;

/** 409 WEEKLY_REVIEW_EXISTS; the problem carries {@code existingId}. */
public class WeeklyReviewExistsException extends ApiException {

	private final UUID existingId;

	public WeeklyReviewExistsException(UUID existingId) {
		super(HttpStatus.CONFLICT, "WEEKLY_REVIEW_EXISTS");
		this.existingId = existingId;
	}

	public UUID existingId() {
		return existingId;
	}

}
