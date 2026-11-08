package com.anafitlab.backend.workout.dto;

import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.workout.entity.WorkoutStatus;

public record ScheduledWorkoutResponse(UUID id, String name, String description,
		List<WorkoutExerciseResponse> exercises, Instant createdAt, Instant updatedAt, UUID clientId,
		String clientFirstName, String clientLastName, LocalDate scheduledDate, WorkoutStatus status,
		RelationshipStatus relationshipStatus, String startTime, Integer durationMinutes,
		String clientTimezone, UUID planId, String planName, Integer dayIndex,
		Instant startedAt, Instant completedAt, String clientNotes, Integer perceivedExertion, Integer rating,
		boolean missed) {

}
