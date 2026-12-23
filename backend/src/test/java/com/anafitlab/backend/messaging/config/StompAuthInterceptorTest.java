package com.anafitlab.backend.messaging.config;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.atomic.AtomicBoolean;

import org.junit.jupiter.api.Test;
import org.springframework.http.HttpHeaders;
import org.springframework.messaging.Message;
import org.springframework.messaging.MessageChannel;
import org.springframework.messaging.MessageDeliveryException;
import org.springframework.messaging.simp.stomp.StompCommand;
import org.springframework.messaging.simp.stomp.StompHeaderAccessor;
import org.springframework.messaging.support.MessageBuilder;
import org.springframework.security.oauth2.jwt.BadJwtException;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.jwt.JwtDecoder;

import com.anafitlab.backend.auth.service.ConsentService;
import com.anafitlab.backend.support.MutableClock;

class StompAuthInterceptorTest {

	private static final Instant NOW = Instant.parse("2026-01-15T10:00:00Z");

	private final UUID userId = UUID.randomUUID();
	private final AtomicBoolean suspended = new AtomicBoolean();
	private final List<Message<?>> sent = new ArrayList<>();
	private final StompSessionExpiry expiry = new StompSessionExpiry((message, timeout) -> sent.add(message),
			new MutableClock(NOW));
	private final ConsentService consents = mock(ConsentService.class);
	private final StompAuthInterceptor interceptor = new StompAuthInterceptor(decoder(), expiry, consents);

	/** Like the real decoder, refuses the token once the account is suspended. */
	private JwtDecoder decoder() {
		return token -> {
			if (suspended.get()) {
				throw new BadJwtException("Account suspended");
			}
			return Jwt.withTokenValue(token).header("alg", "HS256").subject(userId.toString()).claim("role", "COACH")
					.expiresAt(NOW.plusSeconds(60)).build();
		};
	}

	private static Message<?> connectFrame() {
		StompHeaderAccessor accessor = StompHeaderAccessor.create(StompCommand.CONNECT);
		accessor.setSessionId("a");
		accessor.setNativeHeader(HttpHeaders.AUTHORIZATION, "Bearer token");
		accessor.setLeaveMutable(true);
		return MessageBuilder.createMessage(new byte[0], accessor.getMessageHeaders());
	}

	@Test
	void connectRegistersTheSession() {
		interceptor.preSend(connectFrame(), mock(MessageChannel.class));

		expiry.closeForUser(userId, "Some reason");
		assertThat(sent).hasSize(1);
	}

	@Test
	void accountSuspendedWhileConnectingIsRejected() {
		// The consent check runs after the token was accepted and before the session is registered.
		when(consents.isMissing(any(), any())).thenAnswer(invocation -> {
			suspended.set(true);
			expiry.closeForUser(userId, "Account suspended"); // finds no session yet
			return false;
		});

		assertThatThrownBy(() -> interceptor.preSend(connectFrame(), mock(MessageChannel.class)))
				.isInstanceOf(MessageDeliveryException.class).hasMessage("Unauthorized");

		expiry.closeForUser(userId, "Some reason");
		assertThat(sent).as("no session stays registered").isEmpty();
	}

}
