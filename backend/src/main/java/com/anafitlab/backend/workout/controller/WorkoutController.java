package com.anafitlab.backend.workout.controller;

import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.workout.dto.WorkoutRequest;
import com.anafitlab.backend.workout.dto.WorkoutResponse;
import com.anafitlab.backend.workout.service.WorkoutService;

import jakarta.validation.Valid;

@RestController
class WorkoutController {

	private final WorkoutService workouts;

	WorkoutController(WorkoutService workouts) {
		this.workouts = workouts;
	}

	@GetMapping("/coach/workouts/{id}")
	WorkoutResponse get(CurrentUser current, @PathVariable UUID id) {
		return workouts.get(current, id);
	}

	@PostMapping("/coach/workouts")
	@ResponseStatus(HttpStatus.CREATED)
	WorkoutResponse create(CurrentUser current, @Valid @RequestBody WorkoutRequest request) {
		return workouts.create(current, request);
	}

	@PutMapping("/coach/workouts/{id}")
	WorkoutResponse update(CurrentUser current, @PathVariable UUID id, @Valid @RequestBody WorkoutRequest request) {
		return workouts.update(current, id, request);
	}

	@DeleteMapping("/coach/workouts/{id}")
	@ResponseStatus(HttpStatus.NO_CONTENT)
	void delete(CurrentUser current, @PathVariable UUID id) {
		workouts.delete(current, id);
	}

	@PostMapping("/coach/workouts/{id}/duplicate")
	@ResponseStatus(HttpStatus.CREATED)
	WorkoutResponse duplicate(CurrentUser current, @PathVariable UUID id) {
		return workouts.duplicate(current, id);
	}

}
