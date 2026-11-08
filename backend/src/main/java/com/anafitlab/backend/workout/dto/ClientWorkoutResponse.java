package com.anafitlab.backend.workout.dto;

import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

import com.anafitlab.backend.workout.entity.WorkoutStatus;

/** The summary fields plus the content and the execution data. */
public record ClientWorkoutResponse(UUID id, String name, LocalDate scheduledDate, String startTime,
		Integer durationMinutes, WorkoutStatus status, boolean missed, String planName, int exerciseCount,
		int setCount, int doneSetCount, Integer perceivedExertion, Integer rating, String description,
		Instant startedAt, Instant completedAt, String clientNotes, boolean canAct,
		List<ClientWorkoutExerciseResponse> exercises) {

}
