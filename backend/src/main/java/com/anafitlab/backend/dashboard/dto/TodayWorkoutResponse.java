package com.anafitlab.backend.dashboard.dto;

import java.util.UUID;

import com.anafitlab.backend.workout.dto.ClientWorkoutSummary;

public record TodayWorkoutResponse(UUID clientId, String clientName, String clientAvatar,
		ClientWorkoutSummary workout) {
}
