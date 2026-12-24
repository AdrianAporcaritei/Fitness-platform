package com.anafitlab.backend.admin.controller;

import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import com.anafitlab.backend.admin.dto.AdminOverview;
import com.anafitlab.backend.admin.dto.AdminUser;
import com.anafitlab.backend.admin.dto.AdminUserPage;
import com.anafitlab.backend.admin.dto.AdminUserRole;
import com.anafitlab.backend.admin.service.AccountModerationService;
import com.anafitlab.backend.admin.service.AdminUserService;
import com.anafitlab.backend.auth.dto.DeleteAccountRequest;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.common.security.CurrentUser;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.Size;

/** ADMIN only, enforced for /admin/** by SecurityConfig. */
@RestController
class AdminController {

	private final AdminUserService users;

	private final AccountModerationService moderation;

	AdminController(AdminUserService users, AccountModerationService moderation) {
		this.users = users;
		this.moderation = moderation;
	}

	@GetMapping("/admin/overview")
	AdminOverview overview() {
		return users.overview();
	}

	@GetMapping("/admin/users")
	AdminUserPage list(@RequestParam AdminUserRole role,
			@RequestParam(required = false) @Size(max = 100, message = "TOO_LONG") String q,
			@RequestParam(required = false) UserStatus status,
			@RequestParam(defaultValue = "0") @Min(value = 0, message = "MIN") int page,
			@RequestParam(defaultValue = "20") @Min(value = 1, message = "MIN") @Max(value = 100, message = "MAX") int size) {
		return users.list(role, q, status, page, size);
	}

	@GetMapping("/admin/users/{id}")
	AdminUser get(@PathVariable UUID id) {
		return users.get(id);
	}

	@DeleteMapping("/admin/users/{id}")
	@ResponseStatus(HttpStatus.NO_CONTENT)
	void delete(CurrentUser current, @PathVariable UUID id, @Valid @RequestBody DeleteAccountRequest request) {
		moderation.deleteClient(current, id, request);
	}

	@PutMapping("/admin/users/{id}/suspension")
	AdminUser suspend(CurrentUser current, @PathVariable UUID id) {
		return moderation.suspend(current, id);
	}

	@DeleteMapping("/admin/users/{id}/suspension")
	AdminUser reactivate(CurrentUser current, @PathVariable UUID id) {
		return moderation.reactivate(current, id);
	}

	@PostMapping("/admin/users/{id}/verification-email")
	@ResponseStatus(HttpStatus.NO_CONTENT)
	void resendVerification(CurrentUser current, @PathVariable UUID id) {
		moderation.resendVerification(current, id);
	}

}
