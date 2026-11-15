package com.anafitlab.backend.nutrition.controller;

import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import com.anafitlab.backend.common.error.RequestLocaleResolver;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.nutrition.dto.MealPlanCreateRequest;
import com.anafitlab.backend.nutrition.dto.MealPlanDayRequest;
import com.anafitlab.backend.nutrition.dto.MealPlanDetailsRequest;
import com.anafitlab.backend.nutrition.dto.MealPlanPage;
import com.anafitlab.backend.nutrition.dto.MealPlanResponse;
import com.anafitlab.backend.nutrition.service.MealPlanService;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.Size;

/** Coach-only meal-plan templates (SecurityConfig). */
@RestController
class MealPlanController {

	private final MealPlanService plans;

	private final RequestLocaleResolver localeResolver;

	MealPlanController(MealPlanService plans, RequestLocaleResolver localeResolver) {
		this.plans = plans;
		this.localeResolver = localeResolver;
	}

	@GetMapping("/meal-plans")
	MealPlanPage list(CurrentUser current,
			@RequestParam(required = false) @Size(max = 100, message = "TOO_LONG") String q,
			@RequestParam(defaultValue = "0") @Min(value = 0, message = "MIN") int page,
			@RequestParam(defaultValue = "20") @Min(value = 1, message = "MIN") @Max(value = 100, message = "MAX") int size) {
		return plans.list(current, q, page, size);
	}

	@PostMapping("/meal-plans")
	@ResponseStatus(HttpStatus.CREATED)
	MealPlanResponse create(CurrentUser current, @Valid @RequestBody MealPlanCreateRequest body,
			HttpServletRequest request) {
		return plans.create(current, body, language(request));
	}

	@GetMapping("/meal-plans/{id}")
	MealPlanResponse get(CurrentUser current, @PathVariable UUID id, HttpServletRequest request) {
		return plans.get(current, id, language(request));
	}

	@PutMapping("/meal-plans/{id}/days/{dayIndex}")
	MealPlanResponse saveDay(CurrentUser current, @PathVariable UUID id, @PathVariable int dayIndex,
			@Valid @RequestBody MealPlanDayRequest body, HttpServletRequest request) {
		return plans.saveDay(current, id, dayIndex, body, language(request));
	}

	@PutMapping("/meal-plans/{id}")
	MealPlanResponse updateDetails(CurrentUser current, @PathVariable UUID id,
			@Valid @RequestBody MealPlanDetailsRequest body, HttpServletRequest request) {
		return plans.updateDetails(current, id, body, language(request));
	}

	@DeleteMapping("/meal-plans/{id}")
	@ResponseStatus(HttpStatus.NO_CONTENT)
	void delete(CurrentUser current, @PathVariable UUID id) {
		plans.delete(current, id);
	}

	@PostMapping("/meal-plans/{id}/duplicate")
	@ResponseStatus(HttpStatus.CREATED)
	MealPlanResponse duplicate(CurrentUser current, @PathVariable UUID id, HttpServletRequest request) {
		return plans.duplicate(current, id, language(request));
	}

	@PostMapping("/meal-plans/{id}/days")
	MealPlanResponse addDay(CurrentUser current, @PathVariable UUID id, HttpServletRequest request) {
		return plans.addDay(current, id, language(request));
	}

	@PostMapping("/meal-plans/{id}/days/{dayIndex}/duplicate")
	MealPlanResponse duplicateDay(CurrentUser current, @PathVariable UUID id, @PathVariable int dayIndex,
			HttpServletRequest request) {
		return plans.duplicateDay(current, id, dayIndex, language(request));
	}

	@DeleteMapping("/meal-plans/{id}/days/{dayIndex}")
	MealPlanResponse deleteDay(CurrentUser current, @PathVariable UUID id, @PathVariable int dayIndex,
			HttpServletRequest request) {
		return plans.deleteDay(current, id, dayIndex, language(request));
	}

	private String language(HttpServletRequest request) {
		return localeResolver.resolveContentLanguage(request).getLanguage();
	}

}
