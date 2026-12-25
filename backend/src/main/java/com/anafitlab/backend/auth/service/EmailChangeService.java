package com.anafitlab.backend.auth.service;

import java.time.Clock;
import java.util.List;
import java.util.Map;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.auth.dto.ChangeEmailRequest;
import com.anafitlab.backend.auth.entity.ActionTokenPurpose;
import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.common.audit.AuditAction;
import com.anafitlab.backend.common.audit.AuditEntityType;
import com.anafitlab.backend.common.audit.AuditEvent;
import com.anafitlab.backend.common.audit.AuditLog;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.ratelimit.RateLimitProperties;
import com.anafitlab.backend.common.ratelimit.RateLimiter;
import com.anafitlab.backend.common.security.CurrentUser;

/**
 * Changes a user's email once the new address confirms it (decision #65). Every method holds the user row, so a
 * request, a confirmation and a password change of one account run one after the other.
 */
@Service
public class EmailChangeService {

	private final CurrentUserAccounts accounts;
	private final PasswordCheck passwords;
	private final RateLimiter rateLimiter;
	private final RateLimitProperties limits;
	private final UserRegistrar registrar;
	private final ActionTokenService actionTokens;
	private final AccountEmails emails;
	private final RefreshTokenService refreshTokens;
	private final AuditLog audit;
	private final Clock clock;

	EmailChangeService(CurrentUserAccounts accounts, PasswordCheck passwords, RateLimiter rateLimiter,
			RateLimitProperties limits, UserRegistrar registrar, ActionTokenService actionTokens,
			AccountEmails emails, RefreshTokenService refreshTokens, AuditLog audit, Clock clock) {
		this.accounts = accounts;
		this.passwords = passwords;
		this.rateLimiter = rateLimiter;
		this.limits = limits;
		this.registrar = registrar;
		this.actionTokens = actionTokens;
		this.emails = emails;
		this.refreshTokens = refreshTokens;
		this.audit = audit;
		this.clock = clock;
	}

	/** The limit is hit before the address lookup, so it also bounds probing for registered addresses. */
	@Transactional
	public void request(CurrentUser current, ChangeEmailRequest request) {
		AppUser user = accounts.requireForUpdate(current);
		passwords.require(user, request.currentPassword());
		if (request.newEmail().equals(user.getEmail())) {
			throw new ApiException(HttpStatus.BAD_REQUEST, "EMAIL_UNCHANGED");
		}
		hitLimit(user);
		registrar.requireFree(request.newEmail());
		sendLink(user, request.newEmail());
		// An address nobody confirmed may be a mistyped one that belongs to a stranger.
		if (user.getEmailVerifiedAt() != null) {
			emails.sendEmailChangeNotice(user);
		}
	}

	/** A new link to the same address, without another notice. */
	@Transactional
	public void resend(CurrentUser current) {
		AppUser user = accounts.requireForUpdate(current);
		String newEmail = actionTokens.pendingEmail(user.getId())
				.orElseThrow(() -> new ApiException(HttpStatus.CONFLICT, "NO_PENDING_EMAIL_CHANGE"));
		hitLimit(user);
		sendLink(user, newEmail);
	}

	@Transactional
	public void cancel(CurrentUser current) {
		AppUser user = accounts.requireForUpdate(current);
		actionTokens.invalidate(user.getId(), ActionTokenPurpose.EMAIL_CHANGE);
	}

	/**
	 * A refusal rolls everything back, the consumed token included, so the link stays usable. The user is saved before
	 * the bulk updates: they clear the persistence context and would drop unflushed changes. Links sent to the old
	 * address die here, so that mailbox cannot take the account back. An account converted to ADMIN since the request is
	 * refused: an admin's email never changes this way.
	 */
	@Transactional
	public void confirm(String token) {
		ActionTokenService.EmailChange change = actionTokens.consumeEmailChange(token);
		AppUser user = change.user();
		if (user.getRole() == Role.ADMIN) {
			throw ActionTokenService.invalid();
		}
		if (user.getStatus() == UserStatus.SUSPENDED) {
			throw new ApiException(HttpStatus.FORBIDDEN, "ACCOUNT_SUSPENDED");
		}
		registrar.requireFree(change.newEmail());
		user.setEmail(change.newEmail());
		user.setEmailVerifiedAt(clock.instant());
		if (user.getStatus() == UserStatus.PENDING) {
			user.setStatus(UserStatus.ACTIVE);
		}
		registrar.saveWithUniqueEmail(user);
		actionTokens.invalidate(user.getId(), ActionTokenPurpose.PASSWORD_RESET);
		actionTokens.invalidate(user.getId(), ActionTokenPurpose.EMAIL_VERIFICATION);
		refreshTokens.revokeAllForUser(user.getId());
		audit.record(user.getId(), AuditEvent.of(AuditAction.UPDATE, AuditEntityType.APP_USER, user.getId(),
				user.getId(), Map.of("fields", List.of("email"))));
	}

	private void hitLimit(AppUser user) {
		rateLimiter.hit("email-change", user.getId().toString(), limits.emailChange().limit());
	}

	private void sendLink(AppUser user, String newEmail) {
		emails.sendEmailChangeConfirmation(user, newEmail, actionTokens.issueEmailChange(user, newEmail));
	}

}
