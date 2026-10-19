package com.anafitlab.backend.workout.dto;

import java.util.List;
import java.util.UUID;

import com.anafitlab.backend.workout.entity.Equipment;
import com.anafitlab.backend.workout.entity.MuscleGroup;

public record ExerciseListItem(UUID id, String name, MuscleGroup primaryMuscleGroup,
		List<MuscleGroup> secondaryMuscleGroups, Equipment equipment, ExerciseScope scope) {
}
