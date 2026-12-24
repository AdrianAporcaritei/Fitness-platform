package com.anafitlab.backend.auth.service;

import java.time.Clock;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.OptionalLong;
import java.util.UUID;
import java.util.function.BooleanSupplier;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.TwoFactorBackupCode;
import com.anafitlab.backend.auth.entity.UserTwoFactor;
import com.anafitlab.backend.auth.repository.AppUserRepository;
import com.anafitlab.backend.auth.repository.TwoFactorBackupCodeRepository;
import com.anafitlab.backend.auth.repository.UserTwoFactorRepository;
import com.anafitlab.backend.auth.util.BackupCodes;
import com.anafitlab.backend.auth.util.Base32;
import com.anafitlab.backend.auth.util.Totp;
import com.anafitlab.backend.common.audit.AuditAction;
import com.anafitlab.backend.common.audit.AuditEntityType;
import com.anafitlab.backend.common.audit.AuditEvent;
import com.anafitlab.backend.common.audit.AuditLog;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.ratelimit.RateLimitProperties;
import com.anafitlab.backend.common.ratelimit.RateLimiter;
import com.anafitlab.backend.common.security.CurrentUser;

/**
 * Two-factor login (decision #63): codes from an authenticator app, or one-time backup codes. It applies to any
 * account that has it on, whatever its role; only the endpoints that manage it are ADMIN-only.
 */
@Service
public class TwoFactorService {

	private static final String CODE_BUCKET = "two-factor";

	private final CurrentUserAccounts accounts;
	private final AppUserRepository users;
	private final UserTwoFactorRepository twoFactors;
	private final TwoFactorBackupCodeRepository backupCodes;
	private final TwoFactorCrypto crypto;
	private final PasswordCheck passwords;
	private final RefreshTokenService refreshTokens;
	private final AccountEmails emails;
	private final RateLimiter rateLimiter;
	private final RateLimitProperties limits;
	private final AuditLog audit;
	private final Clock clock;

	TwoFactorService(CurrentUserAccounts accounts, AppUserRepository users, UserTwoFactorRepository twoFactors,
			TwoFactorBackupCodeRepository backupCodes, TwoFactorCrypto crypto, PasswordCheck passwords,
			RefreshTokenService refreshTokens, AccountEmails emails, RateLimiter rateLimiter,
			RateLimitProperties limits, AuditLog audit, Clock clock) {
		this.accounts = accounts;
		this.users = users;
		this.twoFactors = twoFactors;
		this.backupCodes = backupCodes;
		this.crypto = crypto;
		this.passwords = passwords;
		this.refreshTokens = refreshTokens;
		this.emails = emails;
		this.rateLimiter = rateLimiter;
		this.limits = limits;
		this.audit = audit;
		this.clock = clock;
	}

	@Transactional(readOnly = true)
	public TwoFactorState state(CurrentUser current) {
		boolean enabled = twoFactors.findByUserId(current.id()).filter(UserTwoFactor::isEnabled).isPresent();
		return new TwoFactorState(enabled, enabled ? backupCodes.countByUserIdAndUsedAtIsNull(current.id()) : 0);
	}

	/** Nothing applies to sign-in until {@link #confirm}; starting again replaces an unconfirmed key. */
	@Transactional
	public NewTwoFactorKey setUp(CurrentUser current, String password) {
		AppUser user = accounts.require(current);
		passwords.require(user, password);
		users.lockRow(user.getId());
		byte[] secret = Totp.newSecret();
		if (twoFactors.startSetup(user.getId(), crypto.encrypt(secret, user.getId())) == 0) {
			throw new ApiException(HttpStatus.CONFLICT, "TWO_FACTOR_ALREADY_ON");
		}
		return new NewTwoFactorKey(Base32.encode(secret), Totp.uri(secret, user.getEmail()));
	}

	/**
	 * Turns it on with a code from the app, which is then used up. Every session is closed except the one the refresh
	 * token belongs to; the lock on the user makes that include a login that still found it off.
	 * @return the backup codes, which cannot be read again
	 */
	@Transactional
	public List<String> confirm(CurrentUser current, String code, String refreshToken) {
		AppUser user = accounts.require(current);
		UserTwoFactor twoFactor = lock(user.getId())
				.orElseThrow(() -> new ApiException(HttpStatus.CONFLICT, "TWO_FACTOR_NOT_STARTED"));
		if (twoFactor.isEnabled()) {
			throw new ApiException(HttpStatus.CONFLICT, "TWO_FACTOR_ALREADY_ON");
		}
		attempt(user.getId(), () -> useAppCode(twoFactor, code));
		twoFactor.setEnabledAt(clock.instant());
		twoFactors.saveAndFlush(twoFactor);
		List<String> codes = replaceBackupCodes(user.getId());
		emails.sendTwoFactorOn(user);
		record(user, "TWO_FACTOR_ON");
		// Last: the bulk revoke clears the persistence context.
		refreshTokens.revokeAllExceptFamilyOf(user.getId(), refreshToken);
		return codes;
	}

	/** @return the new backup codes, which cannot be read again; the earlier ones stop working */
	@Transactional
	public List<String> newBackupCodes(CurrentUser current, String password, String code) {
		AppUser user = accounts.require(current);
		requirePasswordAndCode(user, password, code);
		List<String> codes = replaceBackupCodes(user.getId());
		record(user, "TWO_FACTOR_BACKUP_CODES");
		return codes;
	}

	@Transactional
	public void disable(CurrentUser current, String password, String code) {
		AppUser user = accounts.require(current);
		UserTwoFactor twoFactor = requirePasswordAndCode(user, password, code);
		backupCodes.deleteAllForUser(user.getId());
		twoFactors.delete(twoFactor);
		emails.sendTwoFactorOff(user);
		record(user, "TWO_FACTOR_OFF");
	}

	/**
	 * The second step of signing in or resetting a password. Does nothing if two-factor login is off for the user;
	 * otherwise the code is used up, unless the caller's transaction rolls back. A missing code costs no attempt.
	 * <p>
	 * Locks the {@code app_user} row, then the {@code user_two_factor} row. Every transaction that needs both takes
	 * them in this order: a login changes the user only afterwards, while a reset has locked the user already, so the
	 * other order would deadlock. Nothing may read the {@code user_two_factor} row earlier in the same transaction:
	 * the lock would then return the entity as it was first read, and a code used up meanwhile would pass again.
	 */
	@Transactional(propagation = Propagation.MANDATORY)
	public void requireCode(AppUser user, String code) {
		UserTwoFactor twoFactor = lockEnabled(user.getId());
		if (twoFactor == null) {
			return;
		}
		if (code == null || code.isBlank()) {
			throw new ApiException(HttpStatus.FORBIDDEN, "TWO_FACTOR_REQUIRED");
		}
		useCode(twoFactor, code);
	}

	private UserTwoFactor requirePasswordAndCode(AppUser user, String password, String code) {
		passwords.require(user, password);
		UserTwoFactor twoFactor = lockEnabled(user.getId());
		if (twoFactor == null) {
			throw new ApiException(HttpStatus.CONFLICT, "TWO_FACTOR_OFF");
		}
		useCode(twoFactor, code);
		return twoFactor;
	}

	/** Always the user first; {@link #requireCode} says why. */
	private Optional<UserTwoFactor> lock(UUID userId) {
		users.lockRow(userId);
		return twoFactors.findForUpdateByUserId(userId);
	}

	/** The locked row, or null while two-factor login is off. */
	private UserTwoFactor lockEnabled(UUID userId) {
		return lock(userId).filter(UserTwoFactor::isEnabled).orElse(null);
	}

	private void useCode(UserTwoFactor twoFactor, String code) {
		attempt(twoFactor.getUserId(), () -> useAppCode(twoFactor, code) || useBackupCode(twoFactor, code));
	}

	/** Counted before the check, so parallel guesses cannot slip under the limit; a right code gives it back. */
	private void attempt(UUID userId, BooleanSupplier useCode) {
		rateLimiter.hit(CODE_BUCKET, userId.toString(), limits.twoFactor().limit());
		if (!useCode.getAsBoolean()) {
			throw new ApiException(HttpStatus.BAD_REQUEST, "INVALID_TWO_FACTOR_CODE");
		}
		rateLimiter.refund(CODE_BUCKET, userId.toString());
	}

	/** The caller holds the lock on the row. */
	private boolean useAppCode(UserTwoFactor twoFactor, String code) {
		byte[] secret = crypto.decrypt(twoFactor.getSecretEncrypted(), twoFactor.getUserId());
		OptionalLong step = Totp.matchingStep(secret, code, clock.instant());
		Long lastUsed = twoFactor.getLastUsedStep();
		if (step.isEmpty() || (lastUsed != null && step.getAsLong() <= lastUsed)) {
			return false;
		}
		twoFactor.setLastUsedStep(step.getAsLong());
		return true;
	}

	/** The caller holds the lock on the user's two-factor row. */
	private boolean useBackupCode(UserTwoFactor twoFactor, String code) {
		String hash = crypto.hashBackupCode(BackupCodes.normalize(code));
		return backupCodes.findByUserIdAndCodeHashAndUsedAtIsNull(twoFactor.getUserId(), hash).map(found -> {
			found.setUsedAt(clock.instant());
			return true;
		}).orElse(false);
	}

	private List<String> replaceBackupCodes(UUID userId) {
		backupCodes.deleteAllForUser(userId);
		List<String> codes = BackupCodes.generate();
		backupCodes.saveAll(codes.stream()
				.map(code -> new TwoFactorBackupCode(userId, crypto.hashBackupCode(BackupCodes.normalize(code)))).toList());
		return codes;
	}

	private void record(AppUser user, String reason) {
		audit.record(user.getId(), AuditEvent.of(AuditAction.UPDATE, AuditEntityType.APP_USER, user.getId(),
				user.getId(), Map.of("reason", reason)));
	}

}
