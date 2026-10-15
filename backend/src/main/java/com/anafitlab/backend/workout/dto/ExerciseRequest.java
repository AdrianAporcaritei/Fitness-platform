package com.anafitlab.backend.workout.dto;

import java.util.List;

import com.anafitlab.backend.common.validation.ValidSecondaryMuscles;
import com.anafitlab.backend.workout.entity.Equipment;
import com.anafitlab.backend.workout.entity.MuscleGroup;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

@ValidSecondaryMuscles
public record ExerciseRequest(
		@NotBlank(message = "REQUIRED") @Size(max = 120, message = "TOO_LONG") String name,
		@NotNull(message = "REQUIRED") MuscleGroup primaryMuscleGroup,
		List<@NotNull(message = "REQUIRED") MuscleGroup> secondaryMuscleGroups, Equipment equipment,
		@Size(max = 5000, message = "TOO_LONG") String instructions) {

	public ExerciseRequest {
		name = name == null ? null : name.strip();
		secondaryMuscleGroups = secondaryMuscleGroups == null ? List.of() : secondaryMuscleGroups;
		instructions = instructions == null ? "" : instructions;
	}

}
