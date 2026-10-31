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
import com.anafitlab.backend.workout.dto.BookWorkoutRequest;
import com.anafitlab.backend.workout.dto.ScheduledWorkoutRequest;
import com.anafitlab.backend.workout.dto.ScheduledWorkoutResponse;
import com.anafitlab.backend.workout.service.ScheduledWorkoutService;

import jakarta.validation.Valid;

@RestController
class ScheduledWorkoutController {

	private final ScheduledWorkoutService scheduled;

	ScheduledWorkoutController(ScheduledWorkoutService scheduled) {
		this.scheduled = scheduled;
	}

	@PostMapping("/coach/scheduled-workouts")
	@ResponseStatus(HttpStatus.CREATED)
	ScheduledWorkoutResponse book(CurrentUser current, @Valid @RequestBody BookWorkoutRequest request) {
		return scheduled.book(current, request);
	}

	@GetMapping("/coach/scheduled-workouts/{id}")
	ScheduledWorkoutResponse get(CurrentUser current, @PathVariable UUID id) {
		return scheduled.get(current, id);
	}

	@PutMapping("/coach/scheduled-workouts/{id}")
	ScheduledWorkoutResponse update(CurrentUser current, @PathVariable UUID id,
			@Valid @RequestBody ScheduledWorkoutRequest request) {
		return scheduled.update(current, id, request);
	}

	@DeleteMapping("/coach/scheduled-workouts/{id}")
	@ResponseStatus(HttpStatus.NO_CONTENT)
	void delete(CurrentUser current, @PathVariable UUID id) {
		scheduled.delete(current, id);
	}

}
