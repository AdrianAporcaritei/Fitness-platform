package com.anafitlab.backend.messaging.config;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

import org.junit.jupiter.api.Test;
import org.springframework.messaging.Message;
import org.springframework.messaging.simp.stomp.StompHeaderAccessor;

import com.anafitlab.backend.support.MutableClock;

class StompSessionExpiryTest {

	private static final Instant NOW = Instant.parse("2026-01-15T10:00:00Z");

	private final List<Message<?>> sent = new ArrayList<>();
	private final StompSessionExpiry expiry = new StompSessionExpiry((message, timeout) -> sent.add(message),
			new MutableClock(NOW));

	@Test
	void closeForUserClosesOnlyThatUsersSessions() {
		UUID gone = UUID.randomUUID();
		expiry.register("a", NOW.plusSeconds(60), gone);
		expiry.register("b", NOW.plusSeconds(60), gone);
		expiry.register("c", NOW.plusSeconds(60), UUID.randomUUID());

		expiry.closeForUser(gone, "Some reason");

		assertThat(sent).extracting(m -> StompHeaderAccessor.wrap(m).getSessionId()).containsExactlyInAnyOrder("a", "b");
		assertThat(sent).extracting(m -> StompHeaderAccessor.wrap(m).getMessage()).containsOnly("Some reason");

		sent.clear();
		expiry.closeForUser(gone, "Some reason");
		assertThat(sent).isEmpty();
	}

}
