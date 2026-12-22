package com.anafitlab.backend.notification.repository;

import java.sql.Timestamp;
import java.time.Instant;
import java.util.UUID;

import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;

import com.anafitlab.backend.notification.dto.NotificationPayload;
import com.anafitlab.backend.notification.dto.NotificationType;

import tools.jackson.databind.json.JsonMapper;

@Repository
public class NotificationQueries {

	private static final String INSERT = """
			INSERT INTO notification (user_id, related_user_id, type, payload, group_key, created_at)
			VALUES (:userId, :relatedUserId, :type, CAST(:payload AS jsonb), :groupKey, :createdAt)
			""";

	private final JdbcClient jdbc;

	private final JsonMapper json;

	NotificationQueries(JdbcClient jdbc, JsonMapper json) {
		this.jdbc = jdbc;
		this.json = json;
	}

	public UUID insert(UUID userId, UUID relatedUserId, NotificationType type, NotificationPayload payload,
			Instant createdAt) {
		return write(INSERT + "RETURNING id", userId, relatedUserId, type, payload, null, createdAt);
	}

	/** A repeat of the same group key brings the existing row back as new and unread. */
	public UUID upsertGrouped(UUID userId, UUID relatedUserId, NotificationType type, NotificationPayload payload,
			String groupKey, Instant createdAt) {
		return write(INSERT + """
				ON CONFLICT (user_id, group_key) DO UPDATE
				SET related_user_id = EXCLUDED.related_user_id, payload = EXCLUDED.payload,
				    created_at = EXCLUDED.created_at, read_at = NULL
				RETURNING id
				""", userId, relatedUserId, type, payload, groupKey, createdAt);
	}

	public int deleteCreatedBefore(Instant cutoff) {
		return jdbc.sql("DELETE FROM notification WHERE created_at < :cutoff")
			.param("cutoff", Timestamp.from(cutoff))
			.update();
	}

	private UUID write(String sql, UUID userId, UUID relatedUserId, NotificationType type, NotificationPayload payload,
			String groupKey, Instant createdAt) {
		return jdbc.sql(sql)
			.param("userId", userId)
			.param("relatedUserId", relatedUserId)
			.param("type", type.name())
			.param("payload", json.writeValueAsString(payload))
			.param("groupKey", groupKey)
			.param("createdAt", Timestamp.from(createdAt))
			.query(UUID.class)
			.single();
	}

}
