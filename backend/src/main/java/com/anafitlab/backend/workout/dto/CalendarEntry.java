package com.anafitlab.backend.workout.dto;

import java.time.LocalDate;
import java.util.UUID;

import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.workout.entity.WorkoutStatus;

/** One booked workout in the coach's calendar; {@code planId}, {@code planName} and {@code dayIndex} are set for a client-plan workout. */
public record CalendarEntry(UUID id, LocalDate date, String workoutName, UUID clientId, String clientFirstName,
		String clientLastName, WorkoutStatus status, RelationshipStatus relationshipStatus, String startTime,
		Integer durationMinutes, UUID planId, String planName, Integer dayIndex,
		boolean missed, Integer rating) {
}
