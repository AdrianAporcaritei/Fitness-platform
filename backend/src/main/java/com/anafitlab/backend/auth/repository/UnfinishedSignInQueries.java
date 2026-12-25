package com.anafitlab.backend.auth.repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;

/** Sign-ins with the right password whose second step is still missing (decision #64). */
@Repository
public class UnfinishedSignInQueries {

	private final JdbcClient jdbc;

	UnfinishedSignInQueries(JdbcClient jdbc) {
		this.jdbc = jdbc;
	}

	/** Keeps the time of the first attempt from an address. Does nothing if the account was deleted meanwhile. */
	public void add(UUID userId, String ip, Instant startedAt) {
		jdbc.sql("""
				INSERT INTO unfinished_sign_in (user_id, ip, started_at)
				SELECT id, :ip, :startedAt FROM app_user WHERE id = :userId FOR KEY SHARE
				ON CONFLICT (user_id, ip) DO NOTHING
				""").param("userId", userId).param("ip", ip).param("startedAt", Timestamp.from(startedAt)).update();
	}

	public void delete(UUID userId, String ip) {
		jdbc.sql("DELETE FROM unfinished_sign_in WHERE user_id = :userId AND ip = :ip")
				.param("userId", userId).param("ip", ip).update();
	}

	public void deleteAll(UUID userId) {
		jdbc.sql("DELETE FROM unfinished_sign_in WHERE user_id = :userId").param("userId", userId).update();
	}

	public List<UUID> usersWithAnyUntil(Instant startedAt) {
		return jdbc.sql("SELECT DISTINCT user_id FROM unfinished_sign_in WHERE started_at <= :startedAt")
				.param("startedAt", Timestamp.from(startedAt)).query(UUID.class).list();
	}

	/** Deletes and returns them. */
	public List<UnfinishedSignIn> takeUntil(UUID userId, Instant startedAt) {
		return jdbc.sql("""
				DELETE FROM unfinished_sign_in WHERE user_id = :userId AND started_at <= :startedAt
				RETURNING ip, started_at
				""").param("userId", userId).param("startedAt", Timestamp.from(startedAt))
				.query((row, n) -> new UnfinishedSignIn(row.getString("ip"), row.getTimestamp("started_at").toInstant()))
				.list();
	}

	/** @return false if the account was already warned after {@code since}, or no longer has two-factor login */
	public boolean markWarned(UUID userId, Instant now, Instant since) {
		return jdbc.sql("""
				UPDATE user_two_factor SET password_warned_at = :now
				WHERE user_id = :userId AND (password_warned_at IS NULL OR password_warned_at <= :since)
				""").param("userId", userId).param("now", Timestamp.from(now)).param("since", Timestamp.from(since))
				.update() == 1;
	}

	public void clearWarned(UUID userId) {
		jdbc.sql("UPDATE user_two_factor SET password_warned_at = NULL WHERE user_id = :userId")
				.param("userId", userId).update();
	}

	public record UnfinishedSignIn(String ip, Instant startedAt) {
	}

}
