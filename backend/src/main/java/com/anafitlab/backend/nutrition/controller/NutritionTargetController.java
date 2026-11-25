package com.anafitlab.backend.nutrition.controller;

import java.util.List;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.nutrition.dto.NutritionCalculationRequest;
import com.anafitlab.backend.nutrition.dto.NutritionCalculationResponse;
import com.anafitlab.backend.nutrition.dto.NutritionTargetRequest;
import com.anafitlab.backend.nutrition.dto.NutritionTargetResponse;
import com.anafitlab.backend.nutrition.service.NutritionTargetService;

import jakarta.validation.Valid;

/** A client's nutrition targets. Calculating and saving are coach only; reading is open to the client and their coach. */
@RestController
class NutritionTargetController {

	private final NutritionTargetService targets;

	NutritionTargetController(NutritionTargetService targets) {
		this.targets = targets;
	}

	@PostMapping("/clients/{clientId}/nutrition-targets/preview")
	NutritionCalculationResponse preview(CurrentUser current, @PathVariable UUID clientId,
			@Valid @RequestBody NutritionCalculationRequest body) {
		return targets.preview(current, clientId, body);
	}

	@PostMapping("/clients/{clientId}/nutrition-targets")
	@ResponseStatus(HttpStatus.CREATED)
	NutritionTargetResponse create(CurrentUser current, @PathVariable UUID clientId,
			@Valid @RequestBody NutritionTargetRequest body) {
		return targets.create(current, clientId, body);
	}

	@GetMapping("/clients/{clientId}/nutrition-targets")
	List<NutritionTargetResponse> list(CurrentUser current, @PathVariable UUID clientId) {
		return targets.list(current, clientId);
	}

}
