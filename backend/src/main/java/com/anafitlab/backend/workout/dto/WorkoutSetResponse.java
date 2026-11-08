package com.anafitlab.backend.workout.dto;

import java.math.BigDecimal;
import java.time.Instant;

import com.anafitlab.backend.workout.entity.SetType;

/** A set as the coach sees it: the plan, plus what the client logged (null until then, and always null in templates). */
public record WorkoutSetResponse(SetType setType, int reps, BigDecimal weightKg, BigDecimal rpe, Integer actualReps,
		BigDecimal actualWeightKg, BigDecimal actualRpe, Instant completedAt) {

}
