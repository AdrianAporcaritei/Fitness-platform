package com.anafitlab.backend.auth.service;

import java.time.Clock;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionTemplate;

import com.anafitlab.backend.auth.dto.LoginRequest;
import com.anafitlab.backend.auth.dto.LogoutRequest;
import com.anafitlab.backend.auth.dto.RefreshRequest;
import com.anafitlab.backend.auth.dto.RegisterCoachRequest;
import com.anafitlab.backend.auth.dto.TokenResponse;
import com.anafitlab.backend.auth.entity.ActionTokenPurpose;
import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.auth.repository.AppUserRepository;
import com.anafitlab.backend.client.entity.CoachProfile;
import com.anafitlab.backend.client.repository.CoachProfileRepository;
import com.anafitlab.backend.common.audit.AuditAction;
import com.anafitlab.backend.common.audit.AuditEntityType;
import com.anafitlab.backend.common.audit.AuditEvent;
import com.anafitlab.backend.common.audit.AuditLog;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.error.RateLimitedException;
import com.anafitlab.backend.common.ratelimit.RateLimitProperties;
import com.anafitlab.backend.common.ratelimit.RateLimiter;
import com.anafitlab.backend.common.security.CurrentUser;

@Service
public class AuthService {

	/** Shared with {@link PasswordCheck}: wrong passwords count against the same per-email budget. */
	static final String LOGIN_EMAIL_BUCKET = "login-email";

	private static final String LOGIN_IP_BUCKET = "login-ip";

	private final RateLimiter rateLimiter;
	private final RateLimitProperties limits;
	private final CoachSignup coachSignup;
	private final UserRegistrar registrar;
	private final CoachProfileRepository coachProfiles;
	private final ActionTokenService actionTokens;
	private final AccountEmails emails;
	private final SessionFactory sessions;
	private final AppUserRepository users;
	private final PasswordEncoder passwordEncoder;
	private final RefreshTokenService refreshTokens;
	private final Clock clock;
	private final AuditLog audit;
	private final ConsentService consents;
	private final TwoFactorService twoFactor;
	private final PasswordWarnings warnings;
	private final TransactionTemplate transaction;

	/** Verified against when the email is unknown, so both failures cost the same time. */
	private final String dummyHash;

	AuthService(RateLimiter rateLimiter, RateLimitProperties limits, CoachSignup coachSignup,
			UserRegistrar registrar, CoachProfileRepository coachProfiles,
			ActionTokenService actionTokens, AccountEmails emails, SessionFactory sessions, AppUserRepository users,
			PasswordEncoder passwordEncoder, RefreshTokenService refreshTokens, Clock clock, AuditLog audit,
			ConsentService consents, TwoFactorService twoFactor, PasswordWarnings warnings,
			PlatformTransactionManager transactionManager) {
		this.rateLimiter = rateLimiter;
		this.limits = limits;
		this.coachSignup = coachSignup;
		this.registrar = registrar;
		this.coachProfiles = coachProfiles;
		this.actionTokens = actionTokens;
		this.emails = emails;
		this.sessions = sessions;
		this.users = users;
		this.passwordEncoder = passwordEncoder;
		this.refreshTokens = refreshTokens;
		this.clock = clock;
		this.audit = audit;
		this.consents = consents;
		this.twoFactor = twoFactor;
		this.warnings = warnings;
		this.transaction = new TransactionTemplate(transactionManager);
		this.dummyHash = passwordEncoder.encode("dummy-password-for-timing");
	}

	@Transactional
	public TokenResponse registerCoach(RegisterCoachRequest request, String ip) {
		if (!coachSignup.isEnabled()) {
			throw new ApiException(HttpStatus.FORBIDDEN, "COACH_SIGNUP_CLOSED");
		}
		rateLimiter.hit("signup-ip", ip, limits.signupIp().limit());
		AppUser user = registrar.register(Role.COACH, request.toNewUser());
		consents.accept(user, request.consent());
		CoachProfile profile = new CoachProfile();
		profile.setUserId(user.getId());
		profile.setSpecializations(List.of());
		coachProfiles.save(profile);
		String rawToken = actionTokens.issue(user, ActionTokenPurpose.EMAIL_VERIFICATION);
		emails.sendVerification(user, rawToken);
		return sessions.create(user);
	}

	/**
	 * Not transactional itself: the work runs in a {@link TransactionTemplate}, and a failed attempt is recorded
	 * after that transaction has ended, so the request never holds two pool connections at once.
	 */
	public TokenResponse login(LoginRequest request, String ip) {
		try {
			return transaction.execute(status -> authenticate(request, ip));
		}
		catch (LoginRejected rejected) {
			recordFailure(rejected.userId, rejected.reason);
			throw rejected.failure;
		}
		catch (SecondStepMissing stopped) {
			if (stopped.failure.code().equals("INVALID_TWO_FACTOR_CODE")) {
				recordFailure(stopped.userId, stopped.failure.code());
			}
			warnings.signInStopped(stopped.userId, ip);
			throw stopped.failure;
		}
	}

	private TokenResponse authenticate(LoginRequest request, String ip) {
		String email = request.email();
		// Count the attempt before the slow password check so parallel guesses cannot all slip under the limit;
		// a successful login gives the attempt back.
		rateLimiter.hit(LOGIN_EMAIL_BUCKET, email, limits.loginEmail().limit());
		try {
			rateLimiter.hit(LOGIN_IP_BUCKET, ip, limits.loginIp().limit());
		}
		catch (RateLimitedException e) {
			rateLimiter.refund(LOGIN_EMAIL_BUCKET, email);
			throw e;
		}
		AppUser user = users.findByEmail(email).orElse(null);
		String hash = user != null ? user.getPasswordHash() : dummyHash;
		boolean matches = passwordEncoder.matches(request.password(), hash);
		if (user == null || !matches) {
			throw new LoginRejected(user, "INVALID_CREDENTIALS", new ApiException(HttpStatus.UNAUTHORIZED, "INVALID_CREDENTIALS"));
		}
		rateLimiter.refund(LOGIN_EMAIL_BUCKET, email);
		rateLimiter.refund(LOGIN_IP_BUCKET, ip);
		if (user.getStatus() == UserStatus.SUSPENDED) {
			throw new LoginRejected(user, "ACCOUNT_SUSPENDED", new ApiException(HttpStatus.FORBIDDEN, "ACCOUNT_SUSPENDED"));
		}
		requireCode(user, request.code());
		warnings.signInCompleted(user.getId(), ip);
		user.setLastLoginAt(clock.instant());
		audit.record(user.getId(),
				AuditEvent.of(AuditAction.LOGIN, AuditEntityType.APP_USER, user.getId(), user.getId(), null));
		return sessions.create(user);
	}

	/** A wrong code is audited as a failed login; asking for a missing one, or being over the limit, is not. */
	private void requireCode(AppUser user, String code) {
		try {
			twoFactor.requireCode(user, code);
		}
		catch (ApiException e) {
			throw new SecondStepMissing(user.getId(), e);
		}
	}

	/** Own transaction, written after the login transaction rolled back on the 400/401/403. Never stores the email. */
	private void recordFailure(UUID id, String reason) {
		audit.recordIndependently(null,
				AuditEvent.of(AuditAction.LOGIN_FAILED, AuditEntityType.APP_USER, id, id, Map.of("reason", reason)));
	}

	/** Rolls the login transaction back, then is turned into {@code failure} once the failed attempt is audited. */
	private static final class LoginRejected extends RuntimeException {

		private final UUID userId;
		private final String reason;
		private final ApiException failure;

		LoginRejected(AppUser user, String reason, ApiException failure) {
			super(reason, null, false, false);
			this.userId = user == null ? null : user.getId();
			this.reason = reason;
			this.failure = failure;
		}

	}

	/** The password was right but the code missing, wrong or over the limit. Rolls back like {@link LoginRejected}. */
	private static final class SecondStepMissing extends RuntimeException {

		private final UUID userId;
		private final ApiException failure;

		SecondStepMissing(UUID userId, ApiException failure) {
			super(failure.code(), null, false, false);
			this.userId = userId;
			this.failure = failure;
		}

	}

	/** Not transactional itself: the rotation transaction must commit its revocations even on 401/403. */
	public TokenResponse refresh(RefreshRequest request) {
		return sessions.continueSession(refreshTokens.rotate(request.refreshToken()));
	}

	public void logout(LogoutRequest request) {
		refreshTokens.revokeFamilyOf(request.refreshToken());
	}

	public void logoutAll(CurrentUser current) {
		refreshTokens.revokeAllForUser(current.id());
	}

}
