package com.anafitlab.backend.support;

import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Component;

import tools.jackson.core.type.TypeReference;
import tools.jackson.databind.json.JsonMapper;

/** Reads a user's notification rows for assertions, newest first. */
@Component
public class NotificationRows {

	private final JdbcClient jdbc;

	private final JsonMapper json;

	NotificationRows(JdbcClient jdbc, JsonMapper json) {
		this.jdbc = jdbc;
		this.json = json;
	}

	/** Keys: type (String), related_user_id (UUID), payload (parsed Map), read_at (null while unread). */
	public List<Map<String, Object>> forUser(UUID userId) {
		return jdbc.sql("""
				SELECT type, related_user_id, payload::text AS payload, read_at
				FROM notification WHERE user_id = ? ORDER BY created_at DESC, id
				""")
			.param(userId)
			.query((rs, n) -> {
				Map<String, Object> row = new LinkedHashMap<>();
				row.put("type", rs.getString("type"));
				row.put("related_user_id", rs.getObject("related_user_id", UUID.class));
				row.put("payload", json.readValue(rs.getString("payload"), new TypeReference<Map<String, Object>>() {
				}));
				row.put("read_at", rs.getTimestamp("read_at"));
				return row;
			})
			.list();
	}

}
