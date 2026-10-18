package com.anafitlab.backend.profile.controller;

import java.util.List;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.profile.dto.CloseGoalRequest;
import com.anafitlab.backend.profile.dto.GoalResponse;
import com.anafitlab.backend.profile.dto.SaveGoalRequest;
import com.anafitlab.backend.profile.service.GoalService;

import jakarta.validation.Valid;

@RestController
class GoalController {

	private final GoalService goals;

	GoalController(GoalService goals) {
		this.goals = goals;
	}

	@GetMapping("/clients/{clientId}/goals")
	List<GoalResponse> list(CurrentUser current, @PathVariable UUID clientId) {
		return goals.list(current, clientId);
	}

	@PostMapping("/clients/{clientId}/goals")
	@ResponseStatus(HttpStatus.CREATED)
	GoalResponse create(CurrentUser current, @PathVariable UUID clientId,
			@Valid @RequestBody SaveGoalRequest request) {
		return goals.create(current, clientId, request);
	}

	@PutMapping("/clients/{clientId}/goals/{id}")
	GoalResponse update(CurrentUser current, @PathVariable UUID clientId, @PathVariable UUID id,
			@Valid @RequestBody SaveGoalRequest request) {
		return goals.update(current, clientId, id, request);
	}

	@PatchMapping("/clients/{clientId}/goals/{id}")
	GoalResponse close(CurrentUser current, @PathVariable UUID clientId, @PathVariable UUID id,
			@Valid @RequestBody CloseGoalRequest request) {
		return goals.close(current, clientId, id, request.status());
	}

}
