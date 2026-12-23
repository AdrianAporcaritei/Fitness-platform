package com.anafitlab.backend.auth.repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.Collection;
import java.util.UUID;

import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;

import com.anafitlab.backend.auth.entity.ConsentType;

@Repository
public class UserConsentQueries {

	private final JdbcClient jdbc;

	UserConsentQueries(JdbcClient jdbc) {
		this.jdbc = jdbc;
	}

	/** Keeps the first acceptance when the same version is accepted again. */
	public void record(UUID userId, ConsentType type, String version, String locale, Instant acceptedAt) {
		jdbc.sql("""
				INSERT INTO user_consent (user_id, type, version, locale, accepted_at)
				VALUES (:userId, :type, :version, :locale, :acceptedAt)
				ON CONFLICT (user_id, type, version) DO NOTHING
				""")
				.param("userId", userId)
				.param("type", type.name())
				.param("version", version)
				.param("locale", locale)
				.param("acceptedAt", Timestamp.from(acceptedAt))
				.update();
	}

	public boolean hasAll(UUID userId, Collection<ConsentType> types, String version) {
		int found = jdbc.sql("""
				SELECT count(*) FROM user_consent
				WHERE user_id = :userId AND version = :version AND type IN (:types)
				""")
				.param("userId", userId)
				.param("version", version)
				.param("types", types.stream().map(Enum::name).toList())
				.query(Integer.class)
				.single();
		return found == types.size();
	}

}
