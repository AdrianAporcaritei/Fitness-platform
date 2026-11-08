package com.anafitlab.backend.workout.dto;

import java.util.List;
import java.util.UUID;

public record ClientWorkoutExerciseResponse(UUID id, UUID exerciseId, String exerciseName, int position,
		Integer supersetGroup, Integer restSeconds, String coachNotes, LastTime lastTime,
		List<ClientWorkoutSetResponse> sets) {

}
