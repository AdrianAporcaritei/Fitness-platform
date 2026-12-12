package com.anafitlab.backend.dashboard.dto;

import java.util.List;

/** The coach home: totals, today's workouts and the clients and invitations that need attention. */
public record CoachDashboardResponse(DashboardClientsResponse clients, DashboardWeekResponse week,
		DashboardFoodTodayResponse foodToday, List<TodayWorkoutResponse> today, List<AttentionItemResponse> attention) {
}
