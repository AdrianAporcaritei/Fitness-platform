package com.anafitlab.backend.workout.dto;

import java.util.List;
import java.util.UUID;

import com.anafitlab.backend.workout.entity.Equipment;
import com.anafitlab.backend.workout.entity.MuscleGroup;

public record WorkoutExerciseResponse(UUID exerciseId, String name, MuscleGroup primaryMuscleGroup,
		Equipment equipment, ExerciseScope scope, boolean deleted, Integer supersetGroup, Integer restSeconds,
		String coachNotes, List<WorkoutSetResponse> sets) {

}
