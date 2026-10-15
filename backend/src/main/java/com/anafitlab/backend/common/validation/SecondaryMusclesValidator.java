package com.anafitlab.backend.common.validation;

import java.util.HashSet;

import com.anafitlab.backend.workout.dto.ExerciseRequest;

import jakarta.validation.ConstraintValidator;
import jakarta.validation.ConstraintValidatorContext;

public class SecondaryMusclesValidator implements ConstraintValidator<ValidSecondaryMuscles, ExerciseRequest> {

	private static final String FIELD = "secondaryMuscleGroups";

	@Override
	public boolean isValid(ExerciseRequest value, ConstraintValidatorContext context) {
		if (value == null) {
			return true;
		}
		String code = null;
		if (new HashSet<>(value.secondaryMuscleGroups()).size() != value.secondaryMuscleGroups().size()) {
			code = "DUPLICATE_VALUES";
		}
		else if (value.primaryMuscleGroup() != null && value.secondaryMuscleGroups().contains(value.primaryMuscleGroup())) {
			code = "SECONDARY_INCLUDES_PRIMARY";
		}
		if (code == null) {
			return true;
		}
		context.disableDefaultConstraintViolation();
		context.buildConstraintViolationWithTemplate(code).addPropertyNode(FIELD).addConstraintViolation();
		return false;
	}

}
