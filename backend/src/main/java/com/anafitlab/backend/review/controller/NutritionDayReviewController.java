package com.anafitlab.backend.review.controller;

import java.time.LocalDate;
import java.util.UUID;

import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.format.annotation.DateTimeFormat.ISO;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.review.dto.NutritionDayReviewResponse;
import com.anafitlab.backend.review.dto.NutritionDayReviewsResponse;
import com.anafitlab.backend.review.dto.SetNutritionDayReviewRequest;
import com.anafitlab.backend.review.service.NutritionDayReviewService;

import jakarta.validation.Valid;

@RestController
@RequestMapping("/clients/{clientId}/nutrition-day-reviews")
class NutritionDayReviewController {

	private final NutritionDayReviewService reviews;

	NutritionDayReviewController(NutritionDayReviewService reviews) {
		this.reviews = reviews;
	}

	@GetMapping
	NutritionDayReviewsResponse list(CurrentUser current, @PathVariable UUID clientId,
			@RequestParam @DateTimeFormat(iso = ISO.DATE) LocalDate date) {
		return reviews.list(current, clientId, date);
	}

	@PutMapping("/{date}")
	NutritionDayReviewResponse set(CurrentUser current, @PathVariable UUID clientId, @PathVariable @DateTimeFormat(iso = ISO.DATE) LocalDate date,
			@Valid @RequestBody SetNutritionDayReviewRequest request) {
		return reviews.set(current, clientId, date, request);
	}

	@DeleteMapping("/{date}")
	@ResponseStatus(HttpStatus.NO_CONTENT)
	void delete(CurrentUser current, @PathVariable UUID clientId, @PathVariable @DateTimeFormat(iso = ISO.DATE) LocalDate date) {
		reviews.delete(current, clientId, date);
	}

}
