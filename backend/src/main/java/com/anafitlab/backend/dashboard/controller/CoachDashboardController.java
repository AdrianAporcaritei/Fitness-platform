package com.anafitlab.backend.dashboard.controller;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.dashboard.dto.CoachDashboardResponse;
import com.anafitlab.backend.dashboard.service.CoachDashboardService;

/** The coach's home across all clients, read-only. */
@RestController
class CoachDashboardController {

	private final CoachDashboardService dashboard;

	CoachDashboardController(CoachDashboardService dashboard) {
		this.dashboard = dashboard;
	}

	@GetMapping("/coach/dashboard")
	CoachDashboardResponse get(CurrentUser current) {
		return dashboard.dashboard(current);
	}

}
