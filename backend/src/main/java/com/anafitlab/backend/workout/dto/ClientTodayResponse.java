package com.anafitlab.backend.workout.dto;

import java.util.List;

public record ClientTodayResponse(ClientWorkoutSummary inProgress, List<ClientWorkoutSummary> today,
		List<ClientWorkoutSummary> missed, boolean canAct) {

}
