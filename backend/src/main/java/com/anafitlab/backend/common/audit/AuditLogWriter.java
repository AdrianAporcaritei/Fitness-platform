package com.anafitlab.backend.common.audit;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.UUID;

import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import tools.jackson.databind.json.JsonMapper;

/** Append-only insert into audit_log. There is deliberately no update or delete. */
@Repository
public class AuditLogWriter {

	private final NamedParameterJdbcTemplate jdbc;

	private final JsonMapper json;

	AuditLogWriter(NamedParameterJdbcTemplate jdbc, JsonMapper json) {
		this.jdbc = jdbc;
		this.json = json;
	}

	public void insert(UUID actorId, AuditEvent event, String ip, Instant occurredAt) {
		String details = event.details() == null ? null : json.writeValueAsString(event.details());
		jdbc.update("""
				INSERT INTO audit_log (id, actor_user_id, action, entity_type, entity_id, subject_user_id,
				                       ip_address, details, occurred_at)
				VALUES (:id, :actor, :action, :entityType, :entityId, :subject,
				        CAST(:ip AS inet), CAST(:details AS jsonb), :occurredAt)
				""",
				new MapSqlParameterSource("id", UUID.randomUUID()).addValue("actor", actorId)
					.addValue("action", event.action().name())
					.addValue("entityType", event.entityType().table())
					.addValue("entityId", event.entityId())
					.addValue("subject", event.subjectUserId())
					.addValue("ip", ip)
					.addValue("details", details)
					.addValue("occurredAt", Timestamp.from(occurredAt)));
	}

}
