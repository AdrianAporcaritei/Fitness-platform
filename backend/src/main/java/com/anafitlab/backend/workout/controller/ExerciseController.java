package com.anafitlab.backend.workout.controller;

import java.util.UUID;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.workout.dto.ExerciseListPage;
import com.anafitlab.backend.workout.dto.ExerciseListScope;
import com.anafitlab.backend.workout.dto.ExerciseResponse;
import com.anafitlab.backend.workout.entity.Equipment;
import com.anafitlab.backend.workout.entity.MuscleGroup;
import com.anafitlab.backend.workout.service.ExerciseListService;
import com.anafitlab.backend.workout.service.ExerciseService;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.Size;

@RestController
class ExerciseController {

	private final ExerciseListService exerciseList;
	private final ExerciseService exercises;

	ExerciseController(ExerciseListService exerciseList, ExerciseService exercises) {
		this.exerciseList = exerciseList;
		this.exercises = exercises;
	}

	@GetMapping("/coach/exercises")
	ExerciseListPage list(CurrentUser current,
			@RequestParam(required = false) @Size(max = 100, message = "TOO_LONG") String q,
			@RequestParam(required = false) MuscleGroup muscle,
			@RequestParam(required = false) Equipment equipment,
			@RequestParam(defaultValue = "ALL") ExerciseListScope scope,
			@RequestParam(defaultValue = "0") @Min(value = 0, message = "MIN") int page,
			@RequestParam(defaultValue = "20") @Min(value = 1, message = "MIN") @Max(value = 100, message = "MAX") int size) {
		return exerciseList.list(current, q, muscle, equipment, scope, page, size);
	}

	@GetMapping("/coach/exercises/{id}")
	ExerciseResponse get(CurrentUser current, @PathVariable UUID id) {
		return exercises.get(current, id);
	}

}
