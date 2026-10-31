package com.anafitlab.backend.workout.entity;

/** Lifecycle of a booked workout. Library workouts stay PLANNED. */
public enum WorkoutStatus {
	PLANNED, IN_PROGRESS, COMPLETED, SKIPPED
}
