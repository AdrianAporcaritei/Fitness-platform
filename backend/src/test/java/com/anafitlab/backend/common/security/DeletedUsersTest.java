package com.anafitlab.backend.common.security;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.Duration;
import java.time.Instant;
import java.util.UUID;

import org.junit.jupiter.api.Test;

import com.anafitlab.backend.auth.service.AccountDeleted;
import com.anafitlab.backend.support.MutableClock;

class DeletedUsersTest {

	private final MutableClock clock = new MutableClock(Instant.parse("2026-01-15T10:00:00Z"));
	private final DeletedUsers deleted = new DeletedUsers(new JwtProperties("unused", Duration.ofMinutes(15)), clock);

	@Test
	void unknownUserIsNotDeleted() {
		assertThat(deleted.isDeleted(UUID.randomUUID())).isFalse();
	}

	@Test
	void keptForTheAccessTokenLifetime() {
		UUID id = UUID.randomUUID();

		deleted.add(id);

		assertThat(deleted.isDeleted(id)).isTrue();
		clock.advance(Duration.ofMinutes(15).minusSeconds(1));
		assertThat(deleted.isDeleted(id)).isTrue();
		clock.advance(Duration.ofSeconds(1));
		assertThat(deleted.isDeleted(id)).isFalse();
	}

	@Test
	void purgeDropsOnlyExpiredEntries() {
		UUID old = UUID.randomUUID();
		UUID recent = UUID.randomUUID();
		deleted.add(old);
		clock.advance(Duration.ofMinutes(10));
		deleted.add(recent);
		clock.advance(Duration.ofMinutes(5));

		deleted.purgeExpired();

		assertThat(deleted.size()).isEqualTo(1);
		assertThat(deleted.isDeleted(recent)).isTrue();
	}

	@Test
	void accountDeletedEventAddsTheUser() {
		UUID id = UUID.randomUUID();

		deleted.onAccountDeleted(new AccountDeleted(id, null, null));

		assertThat(deleted.isDeleted(id)).isTrue();
	}

}
