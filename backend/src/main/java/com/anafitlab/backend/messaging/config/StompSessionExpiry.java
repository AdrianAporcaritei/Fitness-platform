package com.anafitlab.backend.messaging.config;

import java.time.Clock;
import java.time.Instant;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.context.annotation.Lazy;
import org.springframework.context.event.EventListener;
import org.springframework.messaging.MessageChannel;
import org.springframework.messaging.simp.stomp.StompCommand;
import org.springframework.messaging.simp.stomp.StompHeaderAccessor;
import org.springframework.messaging.support.MessageBuilder;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.event.TransactionPhase;
import org.springframework.transaction.event.TransactionalEventListener;
import org.springframework.web.socket.messaging.SessionDisconnectEvent;

import com.anafitlab.backend.auth.service.AccountDeleted;
import com.anafitlab.backend.auth.service.AccountSuspended;

/**
 * Remembers each STOMP session's user and access-token expiry, and closes sessions: an ERROR frame is sent, after
 * which Spring closes the WebSocket. Expired sessions get "Token expired" (the app reconnects with a refreshed token);
 * the sessions of a deleted account get "Account deleted", those of a suspended one "Account suspended".
 */
@Component
public class StompSessionExpiry {

	private static final Logger log = LoggerFactory.getLogger(StompSessionExpiry.class);

	static final String EXPIRED_MESSAGE = "Token expired";

	static final String ACCOUNT_DELETED_MESSAGE = "Account deleted";

	static final String ACCOUNT_SUSPENDED_MESSAGE = "Account suspended";

	private final Map<String, Session> sessions = new ConcurrentHashMap<>();
	private final MessageChannel clientOutboundChannel;
	private final Clock clock;

	// Lazy: the channel is defined by the broker configuration, which itself needs the interceptor using this bean.
	StompSessionExpiry(@Lazy @Qualifier("clientOutboundChannel") MessageChannel clientOutboundChannel, Clock clock) {
		this.clientOutboundChannel = clientOutboundChannel;
		this.clock = clock;
	}

	void register(String sessionId, Instant expiresAt, UUID userId) {
		sessions.put(sessionId, new Session(expiresAt, userId));
	}

	void unregister(String sessionId) {
		sessions.remove(sessionId);
	}

	@EventListener
	void forget(SessionDisconnectEvent event) {
		unregister(event.getSessionId());
	}

	/** Closes every session whose token has expired (expiry at or before now). */
	@Scheduled(fixedDelay = 30_000)
	public void closeExpired() {
		Instant now = clock.instant();
		sessions.forEach((sessionId, session) -> {
			if (!session.expiresAt().isAfter(now) && sessions.remove(sessionId, session)) {
				close(sessionId, EXPIRED_MESSAGE);
			}
		});
	}

	/** Closes every open session of the user, giving them the message. */
	public void closeForUser(UUID userId, String message) {
		sessions.forEach((sessionId, session) -> {
			if (session.userId().equals(userId) && sessions.remove(sessionId, session)) {
				close(sessionId, message);
			}
		});
	}

	@TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)
	void onAccountDeleted(AccountDeleted event) {
		closeForUser(event.userId(), ACCOUNT_DELETED_MESSAGE);
	}

	@TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)
	void onAccountSuspended(AccountSuspended event) {
		closeForUser(event.userId(), ACCOUNT_SUSPENDED_MESSAGE);
	}

	private void close(String sessionId, String message) {
		StompHeaderAccessor error = StompHeaderAccessor.create(StompCommand.ERROR);
		error.setSessionId(sessionId);
		error.setMessage(message);
		error.setLeaveMutable(true);
		try {
			clientOutboundChannel.send(MessageBuilder.createMessage(new byte[0], error.getMessageHeaders()));
		}
		catch (RuntimeException ex) {
			log.warn("Could not close STOMP session {}", sessionId, ex);
		}
	}

	private record Session(Instant expiresAt, UUID userId) {
	}

}
