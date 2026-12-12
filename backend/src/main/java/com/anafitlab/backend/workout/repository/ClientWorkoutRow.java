package com.anafitlab.backend.workout.repository;

import java.util.UUID;

import com.anafitlab.backend.workout.dto.ClientWorkoutSummary;

/** A workout summary with the client it belongs to, for reads across several clients. */
public record ClientWorkoutRow(UUID clientId, ClientWorkoutSummary workout) {
}
