package com.anafitlab.backend.admin.controller;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import com.anafitlab.backend.admin.dto.BackupCodeList;
import com.anafitlab.backend.admin.dto.TwoFactorActionRequest;
import com.anafitlab.backend.admin.dto.TwoFactorConfirmRequest;
import com.anafitlab.backend.admin.dto.TwoFactorSetup;
import com.anafitlab.backend.admin.dto.TwoFactorSetupRequest;
import com.anafitlab.backend.admin.dto.TwoFactorStatus;
import com.anafitlab.backend.auth.service.NewTwoFactorKey;
import com.anafitlab.backend.auth.service.TwoFactorService;
import com.anafitlab.backend.auth.service.TwoFactorState;
import com.anafitlab.backend.common.security.CurrentUser;

import jakarta.validation.Valid;

/** The caller's own two-factor login. ADMIN only, enforced for /admin/** by SecurityConfig. */
@RestController
class AdminTwoFactorController {

	private final TwoFactorService twoFactor;

	AdminTwoFactorController(TwoFactorService twoFactor) {
		this.twoFactor = twoFactor;
	}

	@GetMapping("/admin/two-factor")
	TwoFactorStatus state(CurrentUser current) {
		TwoFactorState state = twoFactor.state(current);
		return new TwoFactorStatus(state.enabled(), state.backupCodesLeft());
	}

	@PostMapping("/admin/two-factor/setup")
	TwoFactorSetup setUp(CurrentUser current, @Valid @RequestBody TwoFactorSetupRequest request) {
		NewTwoFactorKey key = twoFactor.setUp(current, request.password());
		return new TwoFactorSetup(key.secret(), key.otpauthUri());
	}

	@PostMapping("/admin/two-factor/confirm")
	BackupCodeList confirm(CurrentUser current, @Valid @RequestBody TwoFactorConfirmRequest request) {
		return new BackupCodeList(twoFactor.confirm(current, request.code(), request.refreshToken()));
	}

	@PostMapping("/admin/two-factor/backup-codes")
	BackupCodeList newBackupCodes(CurrentUser current, @Valid @RequestBody TwoFactorActionRequest request) {
		return new BackupCodeList(twoFactor.newBackupCodes(current, request.password(), request.code()));
	}

	@PostMapping("/admin/two-factor/disable")
	@ResponseStatus(HttpStatus.NO_CONTENT)
	void disable(CurrentUser current, @Valid @RequestBody TwoFactorActionRequest request) {
		twoFactor.disable(current, request.password(), request.code());
	}

}
