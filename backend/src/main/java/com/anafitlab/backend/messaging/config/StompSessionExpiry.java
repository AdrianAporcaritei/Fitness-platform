package com.anafitlab.backend.messaging.config;

import java.time.Clock;
import java.time.Instant;
import java.util.Map;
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
import org.springframework.web.socket.messaging.SessionDisconnectEvent;

/**
 * Remembers each STOMP session's access-token expiry and closes sessions past it: an ERROR frame
 * ("Token expired") is sent, after which Spring closes the WebSocket. The app reconnects with a refreshed token.
 */
@Component
public class StompSessionExpiry {

	private static final Logger log = LoggerFactory.getLogger(StompSessionExpiry.class);

	static final String EXPIRED_MESSAGE = "Token expired";

	private final Map<String, Instant> expiries = new ConcurrentHashMap<>();
	private final MessageChannel clientOutboundChannel;
	private final Clock clock;

	// Lazy: the channel is defined by the broker configuration, which itself needs the interceptor using this bean.
	StompSessionExpiry(@Lazy @Qualifier("clientOutboundChannel") MessageChannel clientOutboundChannel, Clock clock) {
		this.clientOutboundChannel = clientOutboundChannel;
		this.clock = clock;
	}

	void register(String sessionId, Instant expiresAt) {
		expiries.put(sessionId, expiresAt);
	}

	@EventListener
	void forget(SessionDisconnectEvent event) {
		expiries.remove(event.getSessionId());
	}

	/** Closes every session whose token has expired (expiry at or before now). */
	@Scheduled(fixedDelay = 30_000)
	public void closeExpired() {
		Instant now = clock.instant();
		expiries.forEach((sessionId, expiresAt) -> {
			if (!expiresAt.isAfter(now) && expiries.remove(sessionId, expiresAt)) {
				close(sessionId);
			}
		});
	}

	private void close(String sessionId) {
		StompHeaderAccessor error = StompHeaderAccessor.create(StompCommand.ERROR);
		error.setSessionId(sessionId);
		error.setMessage(EXPIRED_MESSAGE);
		error.setLeaveMutable(true);
		try {
			clientOutboundChannel.send(MessageBuilder.createMessage(new byte[0], error.getMessageHeaders()));
		}
		catch (RuntimeException ex) {
			log.warn("Could not close expired STOMP session {}", sessionId, ex);
		}
	}

}
