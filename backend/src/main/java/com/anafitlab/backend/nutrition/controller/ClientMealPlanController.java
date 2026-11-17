package com.anafitlab.backend.nutrition.controller;

import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import com.anafitlab.backend.common.error.RequestLocaleResolver;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.nutrition.dto.AssignMealPlanRequest;
import com.anafitlab.backend.nutrition.dto.ClientMealPlanResponse;
import com.anafitlab.backend.nutrition.dto.ClientMealDayResponse;
import com.anafitlab.backend.nutrition.dto.MealDayRangeResponse;
import com.anafitlab.backend.nutrition.service.ClientMealDayService;
import com.anafitlab.backend.nutrition.service.ClientMealPlanService;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;

/** Meal plans assigned to clients. Assign is coach only; the list is open to the client and their coach. */
@RestController
class ClientMealPlanController {

	private final ClientMealPlanService plans;

	private final ClientMealDayService mealDays;

	private final RequestLocaleResolver localeResolver;

	ClientMealPlanController(ClientMealPlanService plans, ClientMealDayService mealDays,
			RequestLocaleResolver localeResolver) {
		this.plans = plans;
		this.mealDays = mealDays;
		this.localeResolver = localeResolver;
	}

	@PostMapping("/meal-plans/{id}/assign")
	@ResponseStatus(HttpStatus.CREATED)
	ClientMealPlanResponse assign(CurrentUser current, @PathVariable UUID id,
			@Valid @RequestBody AssignMealPlanRequest body) {
		return plans.assign(current, id, body);
	}

	@GetMapping("/clients/{clientId}/meal-plans")
	List<ClientMealPlanResponse> list(CurrentUser current, @PathVariable UUID clientId) {
		return plans.list(current, clientId);
	}

	@GetMapping("/clients/{clientId}/meal-days")
	MealDayRangeResponse range(CurrentUser current, @PathVariable UUID clientId,
			@RequestParam(required = false) LocalDate from, @RequestParam(required = false) LocalDate to) {
		return mealDays.range(current, clientId, from, to);
	}

	@GetMapping("/clients/{clientId}/meal-days/{date}")
	ClientMealDayResponse day(CurrentUser current, @PathVariable UUID clientId, @PathVariable LocalDate date,
			HttpServletRequest request) {
		return mealDays.day(current, clientId, date, localeResolver.resolveContentLanguage(request).getLanguage());
	}

	@PostMapping("/clients/{clientId}/meal-plans/{id}/end")
	ClientMealPlanResponse end(CurrentUser current, @PathVariable UUID clientId, @PathVariable UUID id) {
		return plans.end(current, clientId, id);
	}

	@DeleteMapping("/clients/{clientId}/meal-plans/{id}")
	@ResponseStatus(HttpStatus.NO_CONTENT)
	void delete(CurrentUser current, @PathVariable UUID clientId, @PathVariable UUID id) {
		plans.delete(current, clientId, id);
	}

}
