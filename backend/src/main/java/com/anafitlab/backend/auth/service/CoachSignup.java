package com.anafitlab.backend.auth.service;

import java.util.Map;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.auth.config.SignupProperties;
import com.anafitlab.backend.common.audit.AuditAction;
import com.anafitlab.backend.common.audit.AuditEntityType;
import com.anafitlab.backend.common.audit.AuditEvent;
import com.anafitlab.backend.common.audit.AuditLog;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.common.settings.AppSettings;
import com.anafitlab.backend.common.settings.SettingKey;

/** Whether anyone may register as a coach: the admin's stored choice, or the environment until there is one. */
@Service
public class CoachSignup {

	private final AppSettings settings;

	private final SignupProperties defaults;

	private final AuditLog audit;

	CoachSignup(AppSettings settings, SignupProperties defaults, AuditLog audit) {
		this.settings = settings;
		this.defaults = defaults;
		this.audit = audit;
	}

	public boolean isEnabled() {
		return settings.findBoolean(SettingKey.COACH_SIGNUP_ENABLED).orElse(defaults.coachEnabled());
	}

	/** Choosing the value that already applies writes nothing. */
	@Transactional
	public void setEnabled(CurrentUser admin, boolean enabled) {
		if (isEnabled() == enabled) {
			return;
		}
		SettingKey key = SettingKey.COACH_SIGNUP_ENABLED;
		// Empty when an overlapping request stored the same value first; that one audits the change.
		settings.setBoolean(key, enabled, admin.id())
			.ifPresent(settingId -> audit.record(admin.id(), AuditEvent.of(AuditAction.UPDATE,
					AuditEntityType.APP_SETTING, settingId, null, Map.of("key", key.name(), "enabled", enabled))));
	}

}
