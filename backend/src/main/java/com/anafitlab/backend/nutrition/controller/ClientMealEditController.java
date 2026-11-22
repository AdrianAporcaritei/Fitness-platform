package com.anafitlab.backend.nutrition.controller;

import java.time.LocalDate;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import com.anafitlab.backend.common.error.RequestLocaleResolver;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.nutrition.dto.ClientMealDayResponse;
import com.anafitlab.backend.nutrition.dto.ClientMealRequest;
import com.anafitlab.backend.nutrition.dto.MealItemIngredientAddRequest;
import com.anafitlab.backend.nutrition.dto.MealItemIngredientPatchRequest;
import com.anafitlab.backend.nutrition.dto.MealItemPatchRequest;
import com.anafitlab.backend.nutrition.dto.MealItemRequest;
import com.anafitlab.backend.nutrition.service.ClientMealItemService;
import com.anafitlab.backend.nutrition.service.ClientMealService;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;

/** Edits of a client's meal plan by the client or the plan's coach; every edit returns the edited day. */
@RestController
class ClientMealEditController {

	private final ClientMealItemService items;

	private final ClientMealService meals;

	private final RequestLocaleResolver localeResolver;

	ClientMealEditController(ClientMealItemService items, ClientMealService meals,
			RequestLocaleResolver localeResolver) {
		this.items = items;
		this.meals = meals;
		this.localeResolver = localeResolver;
	}

	@PatchMapping("/clients/{clientId}/meal-items/{id}")
	ClientMealDayResponse patchItem(CurrentUser current, @PathVariable UUID clientId, @PathVariable UUID id,
			@Valid @RequestBody MealItemPatchRequest body, HttpServletRequest request) {
		return items.patchItem(current, clientId, id, body, language(request));
	}

	@PostMapping("/clients/{clientId}/meals/{mealId}/items")
	@ResponseStatus(HttpStatus.CREATED)
	ClientMealDayResponse addItem(CurrentUser current, @PathVariable UUID clientId, @PathVariable UUID mealId,
			@Valid @RequestBody MealItemRequest body, HttpServletRequest request) {
		return items.addItem(current, clientId, mealId, body, language(request));
	}

	@DeleteMapping("/clients/{clientId}/meal-items/{id}")
	ClientMealDayResponse deleteItem(CurrentUser current, @PathVariable UUID clientId, @PathVariable UUID id,
			HttpServletRequest request) {
		return items.deleteItem(current, clientId, id, language(request));
	}

	@PatchMapping("/clients/{clientId}/meal-item-ingredients/{id}")
	ClientMealDayResponse patchIngredient(CurrentUser current, @PathVariable UUID clientId, @PathVariable UUID id,
			@Valid @RequestBody MealItemIngredientPatchRequest body, HttpServletRequest request) {
		return items.patchIngredient(current, clientId, id, body, language(request));
	}

	@PostMapping("/clients/{clientId}/meal-items/{id}/ingredients")
	@ResponseStatus(HttpStatus.CREATED)
	ClientMealDayResponse addIngredient(CurrentUser current, @PathVariable UUID clientId, @PathVariable UUID id,
			@Valid @RequestBody MealItemIngredientAddRequest body, HttpServletRequest request) {
		return items.addIngredient(current, clientId, id, body, language(request));
	}

	@DeleteMapping("/clients/{clientId}/meal-item-ingredients/{id}")
	ClientMealDayResponse deleteIngredient(CurrentUser current, @PathVariable UUID clientId, @PathVariable UUID id,
			HttpServletRequest request) {
		return items.deleteIngredient(current, clientId, id, language(request));
	}

	@PostMapping("/clients/{clientId}/meal-days/{date}/meals")
	@ResponseStatus(HttpStatus.CREATED)
	ClientMealDayResponse addMeal(CurrentUser current, @PathVariable UUID clientId, @PathVariable LocalDate date,
			@Valid @RequestBody ClientMealRequest body, HttpServletRequest request) {
		return meals.addMeal(current, clientId, date, body, language(request));
	}

	@PatchMapping("/clients/{clientId}/meals/{id}")
	ClientMealDayResponse updateMeal(CurrentUser current, @PathVariable UUID clientId, @PathVariable UUID id,
			@Valid @RequestBody ClientMealRequest body, HttpServletRequest request) {
		return meals.updateMeal(current, clientId, id, body, language(request));
	}

	@DeleteMapping("/clients/{clientId}/meals/{id}")
	ClientMealDayResponse deleteMeal(CurrentUser current, @PathVariable UUID clientId, @PathVariable UUID id,
			HttpServletRequest request) {
		return meals.deleteMeal(current, clientId, id, language(request));
	}

	private String language(HttpServletRequest request) {
		return localeResolver.resolveContentLanguage(request).getLanguage();
	}

}
