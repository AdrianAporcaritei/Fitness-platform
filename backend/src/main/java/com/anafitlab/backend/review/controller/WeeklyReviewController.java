package com.anafitlab.backend.review.controller;

import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.review.dto.CreateWeeklyReviewRequest;
import com.anafitlab.backend.review.dto.UpdateWeeklyReviewRequest;
import com.anafitlab.backend.review.dto.WeeklyReviewPageResponse;
import com.anafitlab.backend.review.dto.WeeklyReviewResponse;
import com.anafitlab.backend.review.service.WeeklyReviewService;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;

@RestController
@RequestMapping("/clients/{clientId}/weekly-reviews")
class WeeklyReviewController {

	private final WeeklyReviewService reviews;

	WeeklyReviewController(WeeklyReviewService reviews) {
		this.reviews = reviews;
	}

	@GetMapping
	WeeklyReviewPageResponse list(CurrentUser current, @PathVariable UUID clientId,
			@RequestParam(defaultValue = "0") @Min(value = 0, message = "MIN") int page,
			@RequestParam(defaultValue = "20") @Min(value = 1, message = "MIN") @Max(value = 100, message = "MAX") int size) {
		return reviews.list(current, clientId, page, size);
	}

	@PostMapping
	@ResponseStatus(HttpStatus.CREATED)
	WeeklyReviewResponse create(CurrentUser current, @PathVariable UUID clientId,
			@Valid @RequestBody CreateWeeklyReviewRequest request) {
		return reviews.create(current, clientId, request);
	}

	@PutMapping("/{id}")
	WeeklyReviewResponse update(CurrentUser current, @PathVariable UUID clientId, @PathVariable UUID id,
			@Valid @RequestBody UpdateWeeklyReviewRequest request) {
		return reviews.update(current, clientId, id, request);
	}

	@DeleteMapping("/{id}")
	@ResponseStatus(HttpStatus.NO_CONTENT)
	void delete(CurrentUser current, @PathVariable UUID clientId, @PathVariable UUID id) {
		reviews.delete(current, clientId, id);
	}

}
