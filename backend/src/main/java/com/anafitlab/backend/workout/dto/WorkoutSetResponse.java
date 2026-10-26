package com.anafitlab.backend.workout.dto;

import java.math.BigDecimal;

import com.anafitlab.backend.workout.entity.SetType;

public record WorkoutSetResponse(SetType setType, int reps, BigDecimal weightKg, BigDecimal rpe) {

}
