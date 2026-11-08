package com.anafitlab.backend.workout.dto;

import java.time.LocalDate;
import java.util.UUID;

import com.anafitlab.backend.workout.entity.WorkoutStatus;

/** One workout in a client's list; startTime is HH:mm, planName null for a plain booking. */
public record ClientWorkoutSummary(UUID id, String name, LocalDate scheduledDate, String startTime,
		Integer durationMinutes, WorkoutStatus status, boolean missed, String planName, int exerciseCount,
		int setCount, int doneSetCount, Integer perceivedExertion, Integer rating) {

}
