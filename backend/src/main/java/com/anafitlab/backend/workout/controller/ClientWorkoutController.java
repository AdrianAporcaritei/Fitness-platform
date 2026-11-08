package com.anafitlab.backend.workout.controller;

import java.util.UUID;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.workout.dto.ClientTodayResponse;
import com.anafitlab.backend.workout.dto.ClientWorkoutPage;
import com.anafitlab.backend.workout.dto.ClientWorkoutResponse;
import com.anafitlab.backend.workout.service.ClientWorkoutService;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;

@RestController
@RequestMapping("/me/workouts")
class ClientWorkoutController {

	private final ClientWorkoutService workouts;

	ClientWorkoutController(ClientWorkoutService workouts) {
		this.workouts = workouts;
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

}
