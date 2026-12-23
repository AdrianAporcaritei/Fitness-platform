package com.anafitlab.backend.admin.service;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.admin.dto.AdminOverview;
import com.anafitlab.backend.admin.dto.AdminUser;
import com.anafitlab.backend.admin.dto.AdminUserPage;
import com.anafitlab.backend.admin.dto.AdminUserRole;
import com.anafitlab.backend.admin.repository.AdminUserQueries;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.auth.service.CoachSignup;
import com.anafitlab.backend.common.error.ApiException;

/** What the admin reads about coach and client accounts. */
@Service
public class AdminUserService {

	private final AdminUserQueries queries;

	private final CoachSignup coachSignup;

	private final Clock clock;

	AdminUserService(AdminUserQueries queries, CoachSignup coachSignup, Clock clock) {
		this.queries = queries;
		this.coachSignup = coachSignup;
		this.clock = clock;
	}

	@Transactional(readOnly = true)
	public AdminOverview overview() {
		Instant now = clock.instant();
		return queries.overview(now.minus(Duration.ofDays(7)), now.minus(Duration.ofDays(30)), coachSignup.isEnabled());
	}

	@Transactional(readOnly = true)
	public AdminUserPage list(AdminUserRole role, String search, UserStatus status, int page, int size) {
		AdminUserQueries.Result result = queries.find(role, search, status, page, size);
		int totalPages = (int) ((result.total() + size - 1) / size);
		return new AdminUserPage(result.rows(), page, size, result.total(), totalPages);
	}

	/** An ADMIN account is answered like an unknown id. */
	@Transactional(readOnly = true)
	public AdminUser get(UUID id) {
		return queries.find(id)
			.orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "USER_NOT_FOUND"));
	}

}
