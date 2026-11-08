package com.anafitlab.backend.workout.service;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.UUID;

import org.springframework.stereotype.Component;

import com.anafitlab.backend.common.error.FieldValidationException;
import com.anafitlab.backend.common.error.FieldValidationException.FieldViolation;
import com.anafitlab.backend.workout.dto.WorkoutExerciseRequest;
import com.anafitlab.backend.workout.dto.WorkoutRequest;
import com.anafitlab.backend.workout.dto.WorkoutSetRequest;
import com.anafitlab.backend.workout.util.SupersetGroups;

/** Cross-field content rules of a workout; single-field rules are Bean Validation on the request records. */
@Component
public class WorkoutContentValidator {

	static final int MAX_EXERCISES = 30;

	static final int MAX_SETS = 20;

	private static final BigDecimal TWO = BigDecimal.valueOf(2);

	/** RPE goes in steps of 0.5 (the 1-10 range is Bean Validation); null is fine. */
	public static boolean isRpeStep(BigDecimal rpe) {
		return rpe == null || rpe.multiply(TWO).remainder(BigDecimal.ONE).signum() == 0;
	}

	/** Cheap shape checks, run before any lookup so an oversized request never reaches the database. */
	public void checkExerciseCount(WorkoutRequest request) {
		int size = request.exercises().size();
		if (size == 0) {
			throw FieldValidationException.of("exercises", "REQUIRED");
		}
		if (size > MAX_EXERCISES) {
			throw FieldValidationException.of("exercises", "TOO_MANY");
		}
	}

	public void validate(WorkoutRequest request, Set<UUID> allowedExerciseIds) {
		checkExerciseCount(request);
		List<WorkoutExerciseRequest> exercises = request.exercises();
		List<FieldViolation> errors = new ArrayList<>();
		Set<Integer> badGroups = new HashSet<>(
				SupersetGroups.invalidIndexes(exercises.stream().map(WorkoutExerciseRequest::supersetGroup).toList()));
		for (int i = 0; i < exercises.size(); i++) {
			WorkoutExerciseRequest exercise = exercises.get(i);
			String path = "exercises[" + i + "]";
			List<WorkoutSetRequest> sets = exercise.sets();
			if (sets.isEmpty()) {
				errors.add(new FieldViolation(path + ".sets", "REQUIRED"));
			}
			else if (sets.size() > MAX_SETS) {
				errors.add(new FieldViolation(path + ".sets", "TOO_MANY"));
			}
			if (!allowedExerciseIds.contains(exercise.exerciseId())) {
				errors.add(new FieldViolation(path + ".exerciseId", "EXERCISE_NOT_AVAILABLE"));
			}
			for (int j = 0; j < sets.size(); j++) {
				if (!isRpeStep(sets.get(j).rpe())) {
					errors.add(new FieldViolation(path + ".sets[" + j + "].rpe", "OUT_OF_RANGE"));
				}
			}
			if (badGroups.contains(i)) {
				errors.add(new FieldViolation(path + ".supersetGroup", "SUPERSET_INVALID"));
			}
		}
		if (!errors.isEmpty()) {
			throw new FieldValidationException(errors);
		}
	}

}
