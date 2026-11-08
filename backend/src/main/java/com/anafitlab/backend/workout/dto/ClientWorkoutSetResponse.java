package com.anafitlab.backend.workout.dto;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

import com.anafitlab.backend.workout.entity.SetType;

public record ClientWorkoutSetResponse(UUID id, int setNumber, SetType setType, int plannedReps,
		BigDecimal plannedWeightKg, BigDecimal plannedRpe, boolean done, Integer actualReps,
		BigDecimal actualWeightKg, BigDecimal actualRpe, Instant completedAt) {

}
