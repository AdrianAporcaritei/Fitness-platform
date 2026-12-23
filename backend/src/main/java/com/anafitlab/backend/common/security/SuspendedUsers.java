package com.anafitlab.backend.common.security;

import java.util.UUID;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;

/**
 * Tells whether an account is suspended, asked for every access token. Always reads the database, so a suspension or
 * reactivation applies to the next request; a database failure fails the request instead of letting the token through.
 */
@Component
public class SuspendedUsers {

	private final JdbcTemplate jdbc;

	SuspendedUsers(JdbcTemplate jdbc) {
		this.jdbc = jdbc;
	}

	public boolean isSuspended(UUID userId) {
		return Boolean.TRUE.equals(jdbc.queryForObject(
				"SELECT EXISTS (SELECT 1 FROM app_user WHERE id = ? AND status = 'SUSPENDED')", Boolean.class, userId));
	}

}
