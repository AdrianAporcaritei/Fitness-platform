package com.anafitlab.backend.workout.controller;

import java.util.UUID;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.workout.dto.ClientTodayResponse;
import com.anafitlab.backend.workout.dto.ClientWorkoutPage;
import com.anafitlab.backend.workout.dto.ClientWorkoutResponse;
import com.anafitlab.backend.workout.dto.ClientWorkoutSetResponse;
import com.anafitlab.backend.workout.dto.FinishWorkoutRequest;
import com.anafitlab.backend.workout.dto.LogSetRequest;
import com.anafitlab.backend.workout.dto.RateWorkoutRequest;
import com.anafitlab.backend.workout.dto.SkipWorkoutRequest;
import com.anafitlab.backend.workout.service.ClientWorkoutService;
import com.anafitlab.backend.workout.service.WorkoutExecutionService;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;

@RestController
@RequestMapping("/me/workouts")
class ClientWorkoutController {

	private final ClientWorkoutService workouts;

	private final WorkoutExecutionService execution;

	ClientWorkoutController(ClientWorkoutService workouts, WorkoutExecutionService execution) {
		this.workouts = workouts;
		this.execution = execution;
	}

	@GetMapping("/today")
	ClientTodayResponse today(CurrentUser current) {
		return workouts.today(current);
	}

	@GetMapping("/upcoming")
	ClientWorkoutPage upcoming(CurrentUser current,
			@RequestParam(defaultValue = "0") @Min(value = 0, message = "MIN") int page,
			@RequestParam(defaultValue = "20") @Min(value = 1, message = "MIN") @Max(value = 100, message = "MAX") int size) {
		return workouts.upcoming(current, page, size);
	}

	@GetMapping("/history")
	ClientWorkoutPage history(CurrentUser current,
			@RequestParam(defaultValue = "0") @Min(value = 0, message = "MIN") int page,
			@RequestParam(defaultValue = "20") @Min(value = 1, message = "MIN") @Max(value = 100, message = "MAX") int size) {
		return workouts.history(current, page, size);
	}

	@GetMapping("/{id}")
	ClientWorkoutResponse get(CurrentUser current, @PathVariable UUID id) {
		return workouts.get(current, id);
	}

	@PostMapping("/{id}/start")
	ClientWorkoutResponse start(CurrentUser current, @PathVariable UUID id) {
		return execution.start(current, id);
	}

	@PostMapping("/{id}/cancel")
	ClientWorkoutResponse cancel(CurrentUser current, @PathVariable UUID id) {
		return execution.cancel(current, id);
	}

	@PostMapping("/{id}/skip")
	ClientWorkoutResponse skip(CurrentUser current, @PathVariable UUID id,
			@Valid @RequestBody(required = false) SkipWorkoutRequest request) {
		return execution.skip(current, id, request);
	}

	@PostMapping("/{id}/finish")
	ClientWorkoutResponse finish(CurrentUser current, @PathVariable UUID id,
			@Valid @RequestBody(required = false) FinishWorkoutRequest request) {
		return execution.finish(current, id, request);
	}

	@PostMapping("/{id}/feedback")
	ClientWorkoutResponse rate(CurrentUser current, @PathVariable UUID id,
			@Valid @RequestBody RateWorkoutRequest request) {
		return execution.rate(current, id, request);
	}

	@PutMapping("/{id}/sets/{setId}")
	ClientWorkoutSetResponse logSet(CurrentUser current, @PathVariable UUID id, @PathVariable UUID setId,
			@Valid @RequestBody LogSetRequest request) {
		return execution.logSet(current, id, setId, request);
	}

}
