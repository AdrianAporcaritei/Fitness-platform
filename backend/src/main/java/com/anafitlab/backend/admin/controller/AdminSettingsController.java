package com.anafitlab.backend.admin.controller;

import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

import com.anafitlab.backend.admin.dto.CoachSignupSetting;
import com.anafitlab.backend.auth.service.CoachSignup;
import com.anafitlab.backend.common.security.CurrentUser;

import jakarta.validation.Valid;

/** ADMIN only, enforced for /admin/** by SecurityConfig. */
@RestController
class AdminSettingsController {

	private final CoachSignup coachSignup;

	AdminSettingsController(CoachSignup coachSignup) {
		this.coachSignup = coachSignup;
	}

	@PutMapping("/admin/settings/coach-signup")
	CoachSignupSetting setCoachSignup(CurrentUser current, @Valid @RequestBody CoachSignupSetting setting) {
		coachSignup.setEnabled(current, setting.enabled());
		return setting;
	}

}
