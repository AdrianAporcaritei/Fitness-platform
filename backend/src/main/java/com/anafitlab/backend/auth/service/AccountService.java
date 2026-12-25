package com.anafitlab.backend.auth.service;

import java.time.Clock;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.auth.dto.ChangePasswordRequest;
import com.anafitlab.backend.auth.dto.TokenResponse;
import com.anafitlab.backend.auth.dto.LegalConsentRequest;
import com.anafitlab.backend.auth.dto.UpdateMeRequest;
import com.anafitlab.backend.auth.dto.UserResponse;
import com.anafitlab.backend.auth.entity.ActionTokenPurpose;
import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.auth.repository.AppUserRepository;
import com.anafitlab.backend.common.audit.AuditAction;
import com.anafitlab.backend.common.audit.AuditEntityType;
import com.anafitlab.backend.common.audit.AuditEvent;
import com.anafitlab.backend.common.audit.AuditLog;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.ratelimit.RateLimitProperties;
import com.anafitlab.backend.common.ratelimit.RateLimiter;
import com.anafitlab.backend.common.security.CurrentUser;

@Service
public class AccountService {

	private final CurrentUserAccounts accounts;
	private final ActionTokenService actionTokens;
	private final AppUserRepository users;
	private final AccountEmails emails;
	private final RateLimiter rateLimiter;
	private final RateLimitProperties limits;
	private final PasswordEncoder passwordEncoder;
	private final PasswordCheck passwords;
	private final RefreshTokenService refreshTokens;
	private final SessionFactory sessions;
	private final Clock clock;
	private final AuditLog audit;
	private final ConsentService consents;
	private final TwoFactorService twoFactor;
	private final PasswordWarnings warnings;

	AccountService(CurrentUserAccounts accounts, ActionTokenService actionTokens, AppUserRepository users,
			AccountEmails emails, RateLimiter rateLimiter, RateLimitProperties limits,
			PasswordEncoder passwordEncoder, PasswordCheck passwords, RefreshTokenService refreshTokens,
			SessionFactory sessions, Clock clock, AuditLog audit, ConsentService consents,
			TwoFactorService twoFactor, PasswordWarnings warnings) {
		this.accounts = accounts;
		this.actionTokens = actionTokens;
		this.users = users;
		this.emails = emails;
		this.rateLimiter = rateLimiter;
		this.limits = limits;
		this.passwordEncoder = passwordEncoder;
		this.passwords = passwords;
		this.refreshTokens = refreshTokens;
		this.sessions = sessions;
		this.clock = clock;
		this.audit = audit;
		this.consents = consents;
		this.twoFactor = twoFactor;
		this.warnings = warnings;
	}

	@Transactional(readOnly = true)
	public UserResponse me(CurrentUser current) {
		return sessions.response(accounts.require(current));
	}

	@Transactional
	public UserResponse updateMe(CurrentUser current, UpdateMeRequest request) {
		AppUser user = accounts.require(current);
		if (request.firstName() != null) {
			user.setFirstName(request.firstName().strip());
		}
		if (request.lastName() != null) {
			user.setLastName(request.lastName().strip());
		}
		if (request.locale() != null) {
			user.setLocale(request.locale());
		}
		if (request.timezone() != null) {
			user.setTimezone(request.timezone());
		}
		if (request.avatar() != null) {
			user.setAvatar(request.avatar().isEmpty() ? null : request.avatar());
		}
		return sessions.response(users.save(user));
	}

	@Transactional
	public UserResponse acceptConsents(CurrentUser current, LegalConsentRequest request) {
		AppUser user = accounts.require(current);
		consents.accept(user, request);
		return sessions.response(user);
	}

	/** PENDING becomes ACTIVE; SUSPENDED stays SUSPENDED but is marked verified. */
	@Transactional
	public void verifyEmail(String token) {
		AppUser user = actionTokens.consume(token, ActionTokenPurpose.EMAIL_VERIFICATION);
		if (user.getEmailVerifiedAt() == null) {
			user.setEmailVerifiedAt(clock.instant());
		}
		if (user.getStatus() == UserStatus.PENDING) {
			user.setStatus(UserStatus.ACTIVE);
		}
		users.save(user);
	}

	/** Counts against the limit even for users who are not PENDING (a 204 no-op). */
	@Transactional
	public void resendVerification(CurrentUser current) {
		hitResendLimit(current.id());
		AppUser user = accounts.requireForUpdate(current);
		if (user.getStatus() != UserStatus.PENDING) {
			return;
		}
		issueVerification(user);
	}

	/**
	 * A verification email sent on someone else's behalf, counted against the user's own resend limit. The caller
	 * has locked the user row and checked that the user is PENDING.
	 */
	@Transactional
	public void sendVerification(AppUser user) {
		hitResendLimit(user.getId());
		issueVerification(user);
	}

	private void hitResendLimit(UUID userId) {
		rateLimiter.hit("verify-resend", userId.toString(), limits.verifyResend().limit());
	}

	private void issueVerification(AppUser user) {
		String raw = actionTokens.issue(user, ActionTokenPurpose.EMAIL_VERIFICATION);
		emails.sendVerification(user, raw);
	}

	/**
	 * Indistinguishable for existing, unknown and suspended emails. Both rate-limit hits happen first, so
	 * the outcome never depends on whether the account exists. The user row is locked, so an email change confirmed
	 * meanwhile either invalidates this link or leaves no user with the old email to send it to.
	 */
	@Transactional
	public void requestPasswordReset(String email, String ip) {
		rateLimiter.hit("reset-email", email, limits.resetEmail().limit());
		rateLimiter.hit("reset-ip", ip, limits.resetIp().limit());
		users.findForUpdateByEmail(email).filter(u -> u.getStatus() != UserStatus.SUSPENDED).ifPresent(user -> {
			String raw = actionTokens.issue(user, ActionTokenPurpose.PASSWORD_RESET);
			emails.sendPasswordReset(user, raw);
		});
	}

	/** A reset without a two-factor code. */
	@Transactional
	public TokenResponse confirmPasswordReset(String token, String newPassword) {
		return confirmPasswordReset(token, newPassword, null);
	}

	/**
	 * A missing or wrong two-factor code rolls everything back, the consumed token included, so the link stays
	 * usable. The user is saved before the revoke: the bulk revoke clears the persistence context and would drop
	 * unflushed changes.
	 */
	@Transactional
	public TokenResponse confirmPasswordReset(String token, String newPassword, String code) {
		AppUser user = actionTokens.consume(token, ActionTokenPurpose.PASSWORD_RESET);
		if (user.getStatus() == UserStatus.SUSPENDED) {
			throw new ApiException(HttpStatus.FORBIDDEN, "ACCOUNT_SUSPENDED");
		}
		twoFactor.requireCode(user, code);
		user.setPasswordHash(passwordEncoder.encode(newPassword));
		if (user.getEmailVerifiedAt() == null) {
			user.setEmailVerifiedAt(clock.instant());
		}
		if (user.getStatus() == UserStatus.PENDING) {
			user.setStatus(UserStatus.ACTIVE);
		}
		users.saveAndFlush(user);
		recordPasswordChange(user, "RESET");
		actionTokens.invalidate(user.getId(), ActionTokenPurpose.EMAIL_CHANGE);
		warnings.passwordChanged(user.getId());
		refreshTokens.revokeAllForUser(user.getId());
		return sessions.create(user);
	}

	/**
	 * Cancels a pending email change. The user row is locked before the password is checked, so an email change
	 * requested with the old password is either cancelled here or refused.
	 */
	@Transactional
	public void changePassword(CurrentUser current, ChangePasswordRequest request) {
		AppUser user = accounts.requireForUpdate(current);
		passwords.require(user, request.currentPassword());
		user.setPasswordHash(passwordEncoder.encode(request.newPassword()));
		users.saveAndFlush(user);
		recordPasswordChange(user, "CHANGE");
		actionTokens.invalidate(user.getId(), ActionTokenPurpose.EMAIL_CHANGE);
		warnings.passwordChanged(user.getId());
		refreshTokens.revokeAllExceptFamilyOf(user.getId(), request.refreshToken());
	}

	private void recordPasswordChange(AppUser user, String kind) {
		audit.record(user.getId(), AuditEvent.of(AuditAction.UPDATE, AuditEntityType.APP_USER, user.getId(),
				user.getId(), Map.of("fields", List.of("password"), "kind", kind)));
	}

}
