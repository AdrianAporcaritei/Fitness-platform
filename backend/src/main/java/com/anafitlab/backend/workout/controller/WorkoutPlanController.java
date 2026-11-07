package com.anafitlab.backend.workout.controller;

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

import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.workout.dto.AddPlanWorkoutRequest;
import com.anafitlab.backend.workout.dto.AssignWorkoutPlanRequest;
import com.anafitlab.backend.workout.dto.ChangePlanStartRequest;
import com.anafitlab.backend.workout.dto.MovePlanWorkoutRequest;
import com.anafitlab.backend.workout.dto.PlanWorkoutResponse;
import com.anafitlab.backend.workout.dto.WorkoutPlanKind;
import com.anafitlab.backend.workout.dto.WorkoutPlanPage;
import com.anafitlab.backend.workout.dto.WorkoutPlanRequest;
import com.anafitlab.backend.workout.dto.WorkoutPlanResponse;
import com.anafitlab.backend.workout.dto.WorkoutRequest;
import com.anafitlab.backend.workout.service.ClientPlanService;
import com.anafitlab.backend.workout.service.PlanWorkoutService;
import com.anafitlab.backend.workout.service.WorkoutPlanService;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.Size;

@RestController
class WorkoutPlanController {

	private final WorkoutPlanService plans;

	private final PlanWorkoutService planWorkouts;

	private final ClientPlanService clientPlans;

	WorkoutPlanController(WorkoutPlanService plans, PlanWorkoutService planWorkouts, ClientPlanService clientPlans) {
		this.clientPlans = clientPlans;
		this.plans = plans;
		this.planWorkouts = planWorkouts;
	}

	@GetMapping("/coach/workout-plans")
	WorkoutPlanPage list(CurrentUser current,
			@RequestParam(defaultValue = "TEMPLATE") WorkoutPlanKind kind,
			@RequestParam(required = false) UUID clientId,
			@RequestParam(required = false) @Size(max = 100, message = "TOO_LONG") String q,
			@RequestParam(defaultValue = "0") @Min(value = 0, message = "MIN") int page,
			@RequestParam(defaultValue = "20") @Min(value = 1, message = "MIN") @Max(value = 100, message = "MAX") int size) {
		return plans.list(current, kind, clientId, q, page, size);
	}

	@PostMapping("/coach/workout-plans")
	@ResponseStatus(HttpStatus.CREATED)
	WorkoutPlanResponse create(CurrentUser current, @Valid @RequestBody WorkoutPlanRequest request) {
		return plans.create(current, request);
	}

	@GetMapping("/coach/workout-plans/{id}")
	WorkoutPlanResponse get(CurrentUser current, @PathVariable UUID id) {
		return plans.get(current, id);
	}

	@PutMapping("/coach/workout-plans/{id}")
	WorkoutPlanResponse update(CurrentUser current, @PathVariable UUID id,
			@Valid @RequestBody WorkoutPlanRequest request) {
		return plans.update(current, id, request);
	}

	@DeleteMapping("/coach/workout-plans/{id}")
	@ResponseStatus(HttpStatus.NO_CONTENT)
	void delete(CurrentUser current, @PathVariable UUID id) {
		plans.delete(current, id);
	}

	@PostMapping("/coach/workout-plans/{id}/duplicate")
	@ResponseStatus(HttpStatus.CREATED)
	WorkoutPlanResponse duplicate(CurrentUser current, @PathVariable UUID id) {
		return plans.duplicate(current, id);
	}

	@PostMapping("/coach/workout-plans/{id}/assign")
	@ResponseStatus(HttpStatus.CREATED)
	WorkoutPlanResponse assign(CurrentUser current, @PathVariable UUID id,
			@Valid @RequestBody AssignWorkoutPlanRequest request) {
		return clientPlans.assign(current, id, request);
	}

	@PostMapping("/coach/workout-plans/{id}/end")
	WorkoutPlanResponse end(CurrentUser current, @PathVariable UUID id) {
		return clientPlans.end(current, id);
	}

	@PostMapping("/coach/workout-plans/{id}/start")
	WorkoutPlanResponse changeStart(CurrentUser current, @PathVariable UUID id,
			@Valid @RequestBody ChangePlanStartRequest request) {
		return clientPlans.changeStart(current, id, request);
	}

	@PostMapping("/coach/workout-plans/{id}/workouts")
	@ResponseStatus(HttpStatus.CREATED)
	WorkoutPlanResponse addWorkout(CurrentUser current, @PathVariable UUID id,
			@Valid @RequestBody AddPlanWorkoutRequest request) {
		return planWorkouts.add(current, id, request);
	}

	@GetMapping("/coach/workout-plans/{id}/workouts/{workoutId}")
	PlanWorkoutResponse getWorkout(CurrentUser current, @PathVariable UUID id, @PathVariable UUID workoutId) {
		return planWorkouts.get(current, id, workoutId);
	}

	@PutMapping("/coach/workout-plans/{id}/workouts/{workoutId}")
	PlanWorkoutResponse updateWorkout(CurrentUser current, @PathVariable UUID id, @PathVariable UUID workoutId,
			@Valid @RequestBody WorkoutRequest request) {
		return planWorkouts.update(current, id, workoutId, request);
	}

	@PostMapping("/coach/workout-plans/{id}/workouts/{workoutId}/move")
	WorkoutPlanResponse moveWorkout(CurrentUser current, @PathVariable UUID id, @PathVariable UUID workoutId,
			@Valid @RequestBody MovePlanWorkoutRequest request) {
		return planWorkouts.move(current, id, workoutId, request);
	}

	@DeleteMapping("/coach/workout-plans/{id}/workouts/{workoutId}")
	WorkoutPlanResponse removeWorkout(CurrentUser current, @PathVariable UUID id, @PathVariable UUID workoutId) {
		return planWorkouts.remove(current, id, workoutId);
	}

	@PostMapping("/coach/workout-plans/{id}/weeks")
	WorkoutPlanResponse addWeek(CurrentUser current, @PathVariable UUID id) {
		return plans.addWeek(current, id);
	}

	@PostMapping("/coach/workout-plans/{id}/weeks/{week}/duplicate")
	WorkoutPlanResponse duplicateWeek(CurrentUser current, @PathVariable UUID id, @PathVariable int week) {
		return plans.duplicateWeek(current, id, week);
	}

	@DeleteMapping("/coach/workout-plans/{id}/weeks/{week}")
	WorkoutPlanResponse deleteWeek(CurrentUser current, @PathVariable UUID id, @PathVariable int week) {
		return plans.deleteWeek(current, id, week);
	}

}
