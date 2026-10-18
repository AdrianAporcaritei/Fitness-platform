package com.anafitlab.backend.profile.dto;

import com.anafitlab.backend.profile.entity.GoalStatus;

import jakarta.validation.constraints.NotNull;

public record CloseGoalRequest(@NotNull(message = "REQUIRED") GoalStatus status) {
}
