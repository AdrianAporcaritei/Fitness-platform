package com.anafitlab.backend.nutrition.controller;

import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import com.anafitlab.backend.common.error.RequestLocaleResolver;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.nutrition.dto.MealPlanCreateRequest;
import com.anafitlab.backend.nutrition.dto.MealPlanDayRequest;
import com.anafitlab.backend.nutrition.dto.MealPlanResponse;
import com.anafitlab.backend.nutrition.service.MealPlanService;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;

/** Coach-only meal-plan templates (SecurityConfig). */
@RestController
class MealPlanController {

	private final MealPlanService plans;

	private final RequestLocaleResolver localeResolver;

	MealPlanController(MealPlanService plans, RequestLocaleResolver localeResolver) {
		this.plans = plans;
		this.localeResolver = localeResolver;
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

	private String language(HttpServletRequest request) {
		return localeResolver.resolveContentLanguage(request).getLanguage();
	}

}
