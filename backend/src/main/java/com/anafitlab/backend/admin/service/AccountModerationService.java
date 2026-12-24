package com.anafitlab.backend.admin.service;

import java.util.List;
import java.util.Map;
import java.util.UUID;

import org.springframework.context.ApplicationEventPublisher;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.admin.dto.AdminUser;
import com.anafitlab.backend.auth.dto.DeleteAccountRequest;
import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.auth.repository.AppUserRepository;
import com.anafitlab.backend.auth.service.AccountDeletionService;
import com.anafitlab.backend.auth.service.AccountService;
import com.anafitlab.backend.auth.service.AccountSuspended;
import com.anafitlab.backend.auth.service.RefreshTokenService;
import com.anafitlab.backend.common.audit.AuditAction;
import com.anafitlab.backend.common.audit.AuditEntityType;
import com.anafitlab.backend.common.audit.AuditEvent;
import com.anafitlab.backend.common.audit.AuditLog;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.security.CurrentUser;

/**
 * The admin's changes to coach and client accounts. An ADMIN account is answered like an unknown id, and a call
 * that changes nothing writes no audit entry.
 */
@Service
public class AccountModerationService {

	private final AppUserRepository users;
	private final AdminUserService adminUsers;
	private final AccountService accounts;
	private final RefreshTokenService refreshTokens;
	private final AccountDeletionService deletion;
	private final AuditLog audit;
	private final ApplicationEventPublisher events;

	AccountModerationService(AppUserRepository users, AdminUserService adminUsers, AccountService accounts,
			RefreshTokenService refreshTokens, AccountDeletionService deletion, AuditLog audit,
			ApplicationEventPublisher events) {
		this.users = users;
		this.adminUsers = adminUsers;
		this.accounts = accounts;
		this.refreshTokens = refreshTokens;
		this.deletion = deletion;
		this.audit = audit;
		this.events = events;
	}

	/** The row is locked, so overlapping requests change and audit the account once. */
	@Transactional
	public AdminUser suspend(CurrentUser admin, UUID id) {
		AppUser user = moderated(users.findForUpdateById(id).orElse(null));
		if (user.getStatus() != UserStatus.SUSPENDED) {
			changeStatus(admin, user, UserStatus.SUSPENDED);
			events.publishEvent(new AccountSuspended(id));
			// Last: the bulk revoke clears the persistence context.
			refreshTokens.revokeAllForUser(id);
		}
		return adminUsers.get(id);
	}

	/**
	 * Back to ACTIVE, or to PENDING if the email address was never confirmed. The user signs in again: a login or
	 * refresh racing with the suspension may have stored a token after the suspension revoked them.
	 */
	@Transactional
	public AdminUser reactivate(CurrentUser admin, UUID id) {
		AppUser user = moderated(users.findForUpdateById(id).orElse(null));
		if (user.getStatus() == UserStatus.SUSPENDED) {
			changeStatus(admin, user,
					user.getEmailVerifiedAt() != null ? UserStatus.ACTIVE : UserStatus.PENDING);
			// Last: the bulk revoke clears the persistence context.
			refreshTokens.revokeAllForUser(id);
		}
		return adminUsers.get(id);
	}

	/**
	 * Does not lock the user row: consuming a token locks the token and then the user, so locking the user before
	 * issuing one would take the two in the opposite order.
	 */
	@Transactional
	public void resendVerification(CurrentUser admin, UUID id) {
		AppUser user = moderated(users.findById(id).orElse(null));
		if (user.getStatus() != UserStatus.PENDING) {
			throw new ApiException(HttpStatus.CONFLICT, "USER_NOT_PENDING");
		}
		accounts.sendVerification(user);
		record(admin, user, Map.of("reason", "VERIFICATION_RESENT"));
	}

	/** The entry does not name the client: nothing may identify a deleted account (domain model 8.2). */
	@Transactional
	public void deleteClient(CurrentUser admin, UUID id, DeleteAccountRequest request) {
		deletion.deleteClientAsAdmin(admin, id, request);
		audit.record(admin.id(), AuditEvent.deleted(AuditEntityType.APP_USER, null, null));
	}

	private static AppUser moderated(AppUser user) {
		if (user == null || user.getRole() == Role.ADMIN) {
			throw new ApiException(HttpStatus.NOT_FOUND, "USER_NOT_FOUND");
		}
		return user;
	}

	/** Flushed at once, because the account is read back with JDBC. */
	private void changeStatus(CurrentUser admin, AppUser user, UserStatus status) {
		user.setStatus(status);
		users.saveAndFlush(user);
		record(admin, user, Map.of("fields", List.of("status"), "status", status.name()));
	}

	private void record(CurrentUser admin, AppUser user, Map<String, Object> details) {
		audit.record(admin.id(), AuditEvent.of(AuditAction.UPDATE, AuditEntityType.APP_USER, user.getId(),
				user.getId(), details));
	}

}
