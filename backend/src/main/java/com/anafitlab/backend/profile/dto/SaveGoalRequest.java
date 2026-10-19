package com.anafitlab.backend.profile.dto;

import java.math.BigDecimal;
import java.time.LocalDate;

import com.anafitlab.backend.profile.entity.GoalType;
import com.anafitlab.backend.profile.entity.GoalUnit;

import jakarta.validation.constraints.NotNull;

/** Body of create and full replacement. The description length is checked on the trimmed text in the service. */
public record SaveGoalRequest(@NotNull(message = "REQUIRED") GoalType type, String description,
		BigDecimal startValue, BigDecimal targetValue, GoalUnit unit, LocalDate targetDate) {
}
