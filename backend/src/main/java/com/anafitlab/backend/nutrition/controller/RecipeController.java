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
import com.anafitlab.backend.nutrition.dto.RecipePage;
import com.anafitlab.backend.nutrition.dto.RecipeRequest;
import com.anafitlab.backend.nutrition.dto.RecipeResponse;
import com.anafitlab.backend.nutrition.service.RecipeService;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.Size;

@RestController
class RecipeController {

	private final RecipeService recipes;

	private final RequestLocaleResolver localeResolver;

	RecipeController(RecipeService recipes, RequestLocaleResolver localeResolver) {
		this.recipes = recipes;
		this.localeResolver = localeResolver;
	}

	@GetMapping("/recipes")
	RecipePage list(CurrentUser current,
			@RequestParam(required = false) @Size(max = 100, message = "TOO_LONG") String q,
			@RequestParam(defaultValue = "0") @Min(value = 0, message = "MIN") int page,
			@RequestParam(defaultValue = "20") @Min(value = 1, message = "MIN") @Max(value = 100, message = "MAX") int size) {
		return recipes.list(current, q, page, size);
	}

	@GetMapping("/recipes/{id}")
	RecipeResponse get(CurrentUser current, @PathVariable UUID id, HttpServletRequest request) {
		return recipes.get(current, id, language(request));
	}

	@PostMapping("/recipes")
	@ResponseStatus(HttpStatus.CREATED)
	RecipeResponse create(CurrentUser current, @Valid @RequestBody RecipeRequest body, HttpServletRequest request) {
		return recipes.create(current, body, language(request));
	}

	@PutMapping("/recipes/{id}")
	RecipeResponse update(CurrentUser current, @PathVariable UUID id, @Valid @RequestBody RecipeRequest body,
			HttpServletRequest request) {
		return recipes.update(current, id, body, language(request));
	}

	@DeleteMapping("/recipes/{id}")
	@ResponseStatus(HttpStatus.NO_CONTENT)
	void delete(CurrentUser current, @PathVariable UUID id) {
		recipes.delete(current, id);
	}

	private String language(HttpServletRequest request) {
		return localeResolver.resolveContentLanguage(request).getLanguage();
	}

}
