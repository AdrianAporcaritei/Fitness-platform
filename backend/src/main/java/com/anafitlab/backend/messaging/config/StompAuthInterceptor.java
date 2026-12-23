package com.anafitlab.backend.messaging.config;

import java.security.Principal;
import java.time.Instant;
import java.util.Set;
import java.util.UUID;

import org.springframework.http.HttpHeaders;
import org.springframework.messaging.Message;
import org.springframework.messaging.MessageChannel;
import org.springframework.messaging.MessageDeliveryException;
import org.springframework.messaging.simp.stomp.StompCommand;
import org.springframework.messaging.simp.stomp.StompHeaderAccessor;
import org.springframework.messaging.support.ChannelInterceptor;
import org.springframework.messaging.support.MessageHeaderAccessor;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.security.oauth2.jwt.JwtException;
import org.springframework.stereotype.Component;

import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.service.ConsentService;

/**
 * Guards every inbound STOMP frame. CONNECT needs {@code Authorization: Bearer <access token>} of a COACH or CLIENT who has accepted the legal texts
 * (the session principal's name becomes the user id); SUBSCRIBE is allowed only to {@value #CHAT_DESTINATION}
 * and {@value #NOTIFICATIONS_DESTINATION}; SEND and every other command are refused. A thrown exception makes Spring
 * answer with an ERROR frame and close.
 */
@Component
class StompAuthInterceptor implements ChannelInterceptor {

	static final String CHAT_DESTINATION = "/user/queue/chat";

	static final String NOTIFICATIONS_DESTINATION = "/user/queue/notifications";

	private static final String BEARER = "Bearer ";
	private static final Set<String> ALLOWED_DESTINATIONS = Set.of(CHAT_DESTINATION, NOTIFICATIONS_DESTINATION);
	private static final Set<String> ALLOWED_ROLES = Set.of("COACH", "CLIENT");

	private final JwtDecoder jwtDecoder;
	private final StompSessionExpiry expiry;
	private final ConsentService consents;

	StompAuthInterceptor(JwtDecoder jwtDecoder, StompSessionExpiry expiry, ConsentService consents) {
		this.jwtDecoder = jwtDecoder;
		this.expiry = expiry;
		this.consents = consents;
	}

	@Override
	public Message<?> preSend(Message<?> message, MessageChannel channel) {
		StompHeaderAccessor accessor = MessageHeaderAccessor.getAccessor(message, StompHeaderAccessor.class);
		if (accessor == null) {
			throw reject(message, "Unsupported frame");
		}
		StompCommand command = accessor.getCommand();
		if (command == null) {
			return message; // heartbeat
		}
		switch (command) {
			case CONNECT, STOMP -> connect(message, accessor);
			case SUBSCRIBE -> subscribe(message, accessor);
			case UNSUBSCRIBE, DISCONNECT -> {
			}
			default -> throw reject(message, "Frame not allowed");
		}
		return message;
	}

	private void connect(Message<?> message, StompHeaderAccessor accessor) {
		if (accessor.getUser() != null) {
			throw reject(message, "Already connected");
		}
		String header = accessor.getFirstNativeHeader(HttpHeaders.AUTHORIZATION);
		if (header == null || !header.startsWith(BEARER)) {
			throw reject(message, "Unauthorized");
		}
		String token = header.substring(BEARER.length()).trim();
		Jwt jwt = decode(message, token);
		String role = jwt.getClaimAsString("role");
		Instant expiresAt = jwt.getExpiresAt();
		UUID userId = parseUuid(jwt.getSubject());
		if (userId == null || expiresAt == null || role == null || !ALLOWED_ROLES.contains(role)) {
			throw reject(message, "Unauthorized");
		}
		if (consents.isMissing(userId, Role.valueOf(role))) {
			throw reject(message, "Consent required");
		}
		// Register first, then check the token again: an account suspended or deleted since the first check is seen
		// either here or by the AFTER_COMMIT close, which only finds registered sessions.
		expiry.register(accessor.getSessionId(), expiresAt, userId);
		try {
			decode(message, token);
		}
		catch (MessageDeliveryException ex) {
			expiry.unregister(accessor.getSessionId());
			throw ex;
		}
		accessor.setUser(new ChatPrincipal(userId.toString()));
	}

	private Jwt decode(Message<?> message, String token) {
		try {
			return jwtDecoder.decode(token);
		}
		catch (JwtException ex) {
			throw reject(message, "Unauthorized");
		}
	}

	private void subscribe(Message<?> message, StompHeaderAccessor accessor) {
		if (accessor.getUser() == null) {
			throw reject(message, "Unauthorized");
		}
		String destination = accessor.getDestination();
		if (destination == null || !ALLOWED_DESTINATIONS.contains(destination)) {
			throw reject(message, "Destination not allowed");
		}
	}

	private static UUID parseUuid(String value) {
		if (value == null) {
			return null;
		}
		try {
			return UUID.fromString(value);
		}
		catch (IllegalArgumentException ex) {
			return null;
		}
	}

	private static MessageDeliveryException reject(Message<?> message, String reason) {
		return new MessageDeliveryException(message, reason);
	}

	/** The STOMP session's user: its name is the user id, which {@code convertAndSendToUser} targets. */
	record ChatPrincipal(String name) implements Principal {

		@Override
		public String getName() {
			return name;
		}

	}

}
