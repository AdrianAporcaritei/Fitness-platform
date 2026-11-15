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
import com.anafitlab.backend.nutrition.dto.FoodListScope;
import com.anafitlab.backend.nutrition.dto.FoodPage;
import com.anafitlab.backend.nutrition.dto.FoodRequest;
import com.anafitlab.backend.nutrition.dto.FoodResponse;
import com.anafitlab.backend.nutrition.service.FoodService;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.Size;

@RestController
class FoodController {

	private final FoodService foods;

	private final RequestLocaleResolver localeResolver;

	FoodController(FoodService foods, RequestLocaleResolver localeResolver) {
		this.foods = foods;
		this.localeResolver = localeResolver;
	}

	@GetMapping("/foods")
	FoodPage list(CurrentUser current,
			@RequestParam(required = false) @Size(max = 100, message = "TOO_LONG") String q,
			@RequestParam(required = false) UUID clientId,
			@RequestParam(defaultValue = "ALL") FoodListScope scope,
			@RequestParam(defaultValue = "0") @Min(value = 0, message = "MIN") int page,
			@RequestParam(defaultValue = "20") @Min(value = 1, message = "MIN") @Max(value = 100, message = "MAX") int size,
			HttpServletRequest request) {
		return foods.list(current, q, clientId, scope, localeResolver.resolveContentLanguage(request).getLanguage(), page, size);
	}

	@PostMapping("/foods")
	@ResponseStatus(HttpStatus.CREATED)
	FoodResponse create(CurrentUser current, @Valid @RequestBody FoodRequest request) {
		return foods.create(current, request);
	}

	@PostMapping("/foods/{id}/copy")
	@ResponseStatus(HttpStatus.CREATED)
	FoodResponse copy(CurrentUser current, @PathVariable UUID id, HttpServletRequest request) {
		return foods.copy(current, id, localeResolver.resolveContentLanguage(request).getLanguage());
	}

	@PutMapping("/foods/{id}")
	FoodResponse update(CurrentUser current, @PathVariable UUID id, @Valid @RequestBody FoodRequest request) {
		return foods.update(current, id, request);
	}

	@DeleteMapping("/foods/{id}")
	@ResponseStatus(HttpStatus.NO_CONTENT)
	void delete(CurrentUser current, @PathVariable UUID id) {
		foods.delete(current, id);
	}

}
