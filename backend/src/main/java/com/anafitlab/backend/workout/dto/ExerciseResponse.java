package com.anafitlab.backend.workout.dto;

import java.util.List;
import java.util.UUID;

import com.anafitlab.backend.workout.entity.Equipment;
import com.anafitlab.backend.workout.entity.Exercise;
import com.anafitlab.backend.workout.entity.MuscleGroup;

public record ExerciseResponse(UUID id, String name, MuscleGroup primaryMuscleGroup,
		List<MuscleGroup> secondaryMuscleGroups, Equipment equipment, String instructions, String videoUrl,
		ExerciseScope scope, boolean deleted) {

	public static ExerciseResponse of(Exercise e) {
		return new ExerciseResponse(e.getId(), e.getName(), e.getPrimaryMuscleGroup(),
				e.getSecondaryMuscleGroups().stream().map(MuscleGroup::valueOf).toList(), e.getEquipment(),
				e.getInstructions(), e.getVideoUrl(), e.isGlobal() ? ExerciseScope.GLOBAL : ExerciseScope.MINE,
				e.getDeletedAt() != null);
	}

}
