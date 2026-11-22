package com.anafitlab.backend.nutrition.controller;

import java.util.UUID;

import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.nutrition.dto.NutritionCalculationRequest;
import com.anafitlab.backend.nutrition.dto.NutritionCalculationResponse;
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

}
