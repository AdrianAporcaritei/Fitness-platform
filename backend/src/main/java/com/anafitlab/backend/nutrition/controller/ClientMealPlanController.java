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
import com.anafitlab.backend.nutrition.dto.AssignMealPlanRequest;
import com.anafitlab.backend.nutrition.dto.ClientMealPlanResponse;
import com.anafitlab.backend.nutrition.service.ClientMealPlanService;

import jakarta.validation.Valid;

/** Meal plans assigned to clients. Assign is coach only; the list is open to the client and their coach. */
@RestController
class ClientMealPlanController {

	private final ClientMealPlanService plans;

	ClientMealPlanController(ClientMealPlanService plans) {
		this.plans = plans;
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

}
