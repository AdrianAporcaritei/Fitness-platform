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

	/** False for a user who does not exist: that is an authentication problem, not a missing consent. */
	public boolean isMissingAny(UUID userId, Collection<ConsentType> types, String version) {
		return jdbc.sql("""
				SELECT EXISTS (SELECT 1 FROM app_user u WHERE u.id = :userId AND :required > (
					SELECT count(*) FROM user_consent c
					WHERE c.user_id = u.id AND c.version = :version AND c.type IN (:types)))
				""")
				.param("userId", userId)
				.param("required", types.size())
				.param("version", version)
				.param("types", types.stream().map(Enum::name).toList())
				.query(Boolean.class)
				.single();
	}

}
