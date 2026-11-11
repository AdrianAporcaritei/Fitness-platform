package com.anafitlab.backend.support;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;

import tools.jackson.core.type.TypeReference;
import tools.jackson.databind.json.JsonMapper;

/** Reads audit_log for assertions. The app itself has no read path yet. */
@Component
public class AuditRows {

	public record AuditRow(UUID actorUserId, String action, String entityType, UUID entityId, UUID subjectUserId,
			String ip, Map<String, Object> details, Instant occurredAt) {
	}

	private final JdbcTemplate jdbc;

	private final JsonMapper json;

	AuditRows(JdbcTemplate jdbc, JsonMapper json) {
		this.jdbc = jdbc;
		this.json = json;
	}

	public List<AuditRow> all() {
		return jdbc.query("""
				SELECT actor_user_id, action, entity_type, entity_id, subject_user_id, host(ip_address) AS ip,
				       details::text AS details, occurred_at
				FROM audit_log ORDER BY occurred_at, id
				""", (rs, n) -> {
			String details = rs.getString("details");
			Timestamp at = rs.getTimestamp("occurred_at");
			return new AuditRow(rs.getObject("actor_user_id", UUID.class), rs.getString("action"),
					rs.getString("entity_type"), rs.getObject("entity_id", UUID.class),
					rs.getObject("subject_user_id", UUID.class), rs.getString("ip"),
					details == null ? null : json.readValue(details, new TypeReference<Map<String, Object>>() {
					}), at.toInstant());
		});
	}

}
