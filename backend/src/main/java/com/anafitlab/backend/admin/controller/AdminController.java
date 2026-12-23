package com.anafitlab.backend.admin.controller;

import java.util.UUID;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import com.anafitlab.backend.admin.dto.AdminOverview;
import com.anafitlab.backend.admin.dto.AdminUser;
import com.anafitlab.backend.admin.dto.AdminUserPage;
import com.anafitlab.backend.admin.dto.AdminUserRole;
import com.anafitlab.backend.admin.service.AdminUserService;
import com.anafitlab.backend.auth.entity.UserStatus;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.Size;

/** ADMIN only, enforced for /admin/** by SecurityConfig. */
@RestController
class AdminController {

	private final AdminUserService users;

	AdminController(AdminUserService users) {
		this.users = users;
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

}
