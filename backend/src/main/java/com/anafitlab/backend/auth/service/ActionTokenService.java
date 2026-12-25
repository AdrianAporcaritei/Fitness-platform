package com.anafitlab.backend.auth.service;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.auth.entity.ActionTokenPurpose;
import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.UserActionToken;
import com.anafitlab.backend.auth.repository.AppUserRepository;
import com.anafitlab.backend.auth.repository.UserActionTokenRepository;
import com.anafitlab.backend.auth.util.SecureTokens;
import com.anafitlab.backend.auth.util.TokenHasher;
import com.anafitlab.backend.common.error.ApiException;

/**
 * Single-use links sent by email. Whoever issues or consumes one holds the user row first and only then touches token
 * rows, always in this order, so concurrent uses of one account wait for each other instead of deadlocking.
 */
@Service
public class ActionTokenService {

	/** A consumed email change: the locked user and the address that confirmed it. */
	public record EmailChange(AppUser user, String newEmail) {
	}

	private final UserActionTokenRepository tokens;
	private final AppUserRepository users;
	private final Clock clock;

	ActionTokenService(UserActionTokenRepository tokens, AppUserRepository users, Clock clock) {
		this.tokens = tokens;
		this.users = users;
		this.clock = clock;
	}

	/**
	 * Issues a single-use token, invalidating earlier unused tokens of the same purpose. Returns the raw token. The
	 * caller has locked the user row or has just created the user; otherwise two calls at once could leave two tokens.
	 */
	@Transactional
	public String issue(AppUser user, ActionTokenPurpose purpose) {
		return issue(user, purpose, null);
	}

	/** Like {@link #issue}, for a change to {@code newEmail} (normalized). */
	@Transactional
	public String issueEmailChange(AppUser user, String newEmail) {
		return issue(user, ActionTokenPurpose.EMAIL_CHANGE, newEmail);
	}

	private String issue(AppUser user, ActionTokenPurpose purpose, String newEmail) {
		Instant now = clock.instant();
		tokens.invalidateUnused(user.getId(), purpose, now);
		String raw = SecureTokens.generate();
		UserActionToken token = new UserActionToken();
		token.setUserId(user.getId());
		token.setPurpose(purpose);
		token.setTokenHash(TokenHasher.sha256(raw));
		token.setNewEmail(newEmail);
		token.setExpiresAt(now.plus(ttl(purpose)));
		tokens.save(token);
		return raw;
	}

	/**
	 * Marks a token used and returns its user. Unknown, wrong-purpose, used and expired tokens are
	 * indistinguishable (400 INVALID_TOKEN). The user row is locked so concurrent consumers cannot both succeed
	 * and the caller decides on a status that cannot change before it commits.
	 */
	@Transactional
	public AppUser consume(String raw, ActionTokenPurpose purpose) {
		String hash = TokenHasher.sha256(raw);
		UUID userId = tokens.findUserIdByTokenHashAndPurpose(hash, purpose).orElseThrow(ActionTokenService::invalid);
		AppUser user = users.findForUpdateById(userId).orElseThrow(ActionTokenService::invalid);
		markUsed(hash, purpose);
		return user;
	}

	/**
	 * Like {@link #consume}, for an email change. The user row gets the stronger lock that changing the email needs: a
	 * login or anything else that inserts a row for the user waits here, instead of deadlocking with that update.
	 */
	@Transactional
	public EmailChange consumeEmailChange(String raw) {
		String hash = TokenHasher.sha256(raw);
		UUID userId = tokens.findUserIdByTokenHashAndPurpose(hash, ActionTokenPurpose.EMAIL_CHANGE)
				.orElseThrow(ActionTokenService::invalid);
		users.lockRowForEmailUpdate(userId);
		AppUser user = users.findById(userId).orElseThrow(ActionTokenService::invalid);
		return new EmailChange(user, markUsed(hash, ActionTokenPurpose.EMAIL_CHANGE).getNewEmail());
	}

	/** The address of the user's pending email change. */
	@Transactional(readOnly = true)
	public Optional<String> pendingEmail(UUID userId) {
		return tokens.findFirstByUserIdAndPurposeAndUsedAtIsNullAndExpiresAtAfterOrderByCreatedAtDesc(userId,
				ActionTokenPurpose.EMAIL_CHANGE, clock.instant()).map(UserActionToken::getNewEmail);
	}

	/**
	 * Stops the user's unused tokens of this purpose. The caller holds the user row. Clears the persistence context, so
	 * nothing loaded before may be modified after it.
	 */
	@Transactional
	public void invalidate(UUID userId, ActionTokenPurpose purpose) {
		tokens.invalidateUnused(userId, purpose, clock.instant());
	}

	/** The caller holds the user row, and reads the token only after that, so it sees what others committed. */
	private UserActionToken markUsed(String hash, ActionTokenPurpose purpose) {
		Instant now = clock.instant();
		UserActionToken token = tokens.lockByTokenHashAndPurpose(hash, purpose)
				.filter(t -> t.getUsedAt() == null && now.isBefore(t.getExpiresAt()))
				.orElseThrow(ActionTokenService::invalid);
		token.setUsedAt(now);
		return tokens.save(token);
	}

	private static ApiException invalid() {
		return new ApiException(HttpStatus.BAD_REQUEST, "INVALID_TOKEN");
	}

	private static Duration ttl(ActionTokenPurpose purpose) {
		return switch (purpose) {
			case EMAIL_VERIFICATION -> Duration.ofHours(48);
			case PASSWORD_RESET, EMAIL_CHANGE -> Duration.ofHours(1);
		};
	}

}
