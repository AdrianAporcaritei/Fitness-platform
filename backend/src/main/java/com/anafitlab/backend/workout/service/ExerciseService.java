package com.anafitlab.backend.workout.service;

import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.workout.dto.ExerciseResponse;
import com.anafitlab.backend.workout.entity.Exercise;
import com.anafitlab.backend.workout.repository.ExerciseRepository;

@Service
public class ExerciseService {

	private final ExerciseRepository exercises;

	ExerciseService(ExerciseRepository exercises) {
		this.exercises = exercises;
	}

	@Transactional(readOnly = true)
	public ExerciseResponse get(CurrentUser coach, UUID id) {
		return ExerciseResponse.of(loadReadable(coach, id));
	}

	/** A global exercise or one of the coach's own (deleted included); anything else is not found. */
	Exercise loadReadable(CurrentUser coach, UUID id) {
		return exercises.findById(id)
			.filter(e -> e.isGlobal() || coach.id().equals(e.getOwnerId()))
			.orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "EXERCISE_NOT_FOUND"));
	}

}
