package com.anafitlab.backend.overview.dto;

import java.util.List;

import com.anafitlab.backend.workout.dto.ClientWorkoutSummary;

/** A workout with at most 3 exercise lines. */
public record OverviewWorkoutResponse(ClientWorkoutSummary workout, List<ExerciseLineResponse> exercises,
		int moreExercises) {
}
