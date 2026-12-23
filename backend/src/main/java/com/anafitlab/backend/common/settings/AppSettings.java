package com.anafitlab.backend.common.settings;

import java.sql.Timestamp;
import java.time.Clock;
import java.util.Optional;
import java.util.UUID;

import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

/** Stored values of app_setting. What applies when there is no row is the caller's business. */
@Repository
public class AppSettings {

	private final NamedParameterJdbcTemplate jdbc;

	private final Clock clock;

	AppSettings(NamedParameterJdbcTemplate jdbc, Clock clock) {
		this.jdbc = jdbc;
		this.clock = clock;
	}

	public Optional<Boolean> findBoolean(SettingKey key) {
		return jdbc.queryForList("SELECT value FROM app_setting WHERE setting_key = :key",
				new MapSqlParameterSource("key", key.name()), String.class)
			.stream()
			.findFirst()
			.map(Boolean::parseBoolean);
	}

	/** Inserts or overwrites the setting in one statement and returns the row's id. */
	public UUID setBoolean(SettingKey key, boolean value, UUID updatedBy) {
		return jdbc.queryForObject("""
				INSERT INTO app_setting (setting_key, value, updated_by, created_at, updated_at)
				VALUES (:key, :value, :updatedBy, :now, :now)
				ON CONFLICT (setting_key) DO UPDATE
				SET value = EXCLUDED.value, updated_by = EXCLUDED.updated_by, updated_at = EXCLUDED.updated_at
				RETURNING id
				""",
				new MapSqlParameterSource("key", key.name()).addValue("value", Boolean.toString(value))
					.addValue("updatedBy", updatedBy)
					.addValue("now", Timestamp.from(clock.instant())),
				UUID.class);
	}

}
