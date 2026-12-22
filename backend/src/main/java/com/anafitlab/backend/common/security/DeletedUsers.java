package com.anafitlab.backend.common.security;

import java.time.Clock;
import java.time.Instant;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

import org.springframework.core.Ordered;
import org.springframework.core.annotation.Order;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.event.TransactionPhase;
import org.springframework.transaction.event.TransactionalEventListener;

import com.anafitlab.backend.auth.service.AccountDeleted;

/**
 * Ids of deleted accounts, kept until the last access token issued to them has expired, so such tokens are rejected.
 * In memory, like the rate limiter: single instance, and empty again after a restart.
 */
@Component
public class DeletedUsers {

	private final Map<UUID, Instant> until = new ConcurrentHashMap<>();
	private final JwtProperties properties;
	private final Clock clock;

	DeletedUsers(JwtProperties properties, Clock clock) {
		this.properties = properties;
		this.clock = clock;
	}

	public void add(UUID userId) {
		until.put(userId, clock.instant().plus(properties.accessTokenTtl()));
	}

	public boolean isDeleted(UUID userId) {
		Instant expiresAt = until.get(userId);
		return expiresAt != null && expiresAt.isAfter(clock.instant());
	}

	@Scheduled(fixedDelay = 60_000)
	public void purgeExpired() {
		Instant now = clock.instant();
		until.values().removeIf(expiresAt -> !expiresAt.isAfter(now));
	}

	// First: the token must already be refused when the user's sessions are closed, or they could reconnect.
	@Order(Ordered.HIGHEST_PRECEDENCE)
	@TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)
	void onAccountDeleted(AccountDeleted event) {
		add(event.userId());
	}

	int size() {
		return until.size();
	}

}
