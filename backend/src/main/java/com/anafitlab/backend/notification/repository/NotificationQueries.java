package com.anafitlab.backend.notification.repository;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;

import com.anafitlab.backend.notification.dto.NotificationPayload;
import com.anafitlab.backend.notification.dto.NotificationResponse;
import com.anafitlab.backend.notification.dto.NotificationType;
import com.anafitlab.backend.notification.dto.RelatedUserResponse;

import tools.jackson.databind.json.JsonMapper;

@Repository
public class NotificationQueries {

	private static final String INSERT = """
			INSERT INTO notification (user_id, related_user_id, type, payload, group_key, created_at)
			VALUES (:userId, :relatedUserId, :type, CAST(:payload AS jsonb), :groupKey, :createdAt)
			""";

	/**
	 * One row as its recipient sees it. {@code available} mirrors what opening the target would allow: a coach needs a
	 * current relationship, and the target must still exist. Each payload id is read only in the branch of its type.
	 */
	private static final String SELECT = """
			SELECT n.id, n.type, n.payload, n.created_at, n.read_at,
			       u.id AS related_id, u.first_name, u.last_name,
			       CASE
			         WHEN n.type IN ('WORKOUT_COMPLETED', 'WORKOUT_SKIPPED') THEN link.current AND EXISTS (
			           SELECT 1 FROM workout w WHERE w.id = CAST(n.payload ->> 'workoutId' AS uuid))
			         WHEN n.type = 'RECIPE_CUSTOMIZED' THEN link.current
			         WHEN n.type = 'WORKOUT_ASSIGNED' AND n.payload ->> 'kind' = 'BOOKING' THEN EXISTS (
			           SELECT 1 FROM workout w
			           WHERE w.id = CAST(n.payload ->> 'workoutId' AS uuid) AND w.client_id = n.user_id)
			         WHEN n.type = 'WORKOUT_ASSIGNED' THEN EXISTS (
			           SELECT 1 FROM workout_plan p WHERE p.id = CAST(n.payload ->> 'planId' AS uuid))
			         WHEN n.type = 'MEAL_PLAN_ASSIGNED' THEN EXISTS (
			           SELECT 1 FROM meal_plan m WHERE m.id = CAST(n.payload ->> 'planId' AS uuid))
			         WHEN n.type = 'WEEKLY_REVIEW_POSTED' THEN EXISTS (
			           SELECT 1 FROM weekly_review r WHERE r.id = CAST(n.payload ->> 'reviewId' AS uuid))
			         WHEN n.type = 'TASK_ASSIGNED' THEN EXISTS (
			           SELECT 1 FROM task t WHERE t.id = CAST(n.payload ->> 'taskId' AS uuid))
			         WHEN n.type = 'TASK_COMPLETED' THEN link.current AND EXISTS (
			           SELECT 1 FROM task t WHERE t.id = CAST(n.payload ->> 'taskId' AS uuid))
			         ELSE true
			       END AS available
			FROM notification n
			JOIN app_user u ON u.id = n.related_user_id
			CROSS JOIN LATERAL (SELECT EXISTS (
			  SELECT 1 FROM coach_client c
			  WHERE c.coach_id = n.user_id AND c.client_id = n.related_user_id
			    AND c.status IN ('ACTIVE', 'PAUSED')) AS current) link
			WHERE n.user_id = :userId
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

	/** Newest first. */
	public List<NotificationResponse> findPage(UUID userId, int size, long offset) {
		return jdbc.sql(SELECT + "ORDER BY n.created_at DESC, n.id DESC LIMIT :size OFFSET :offset")
			.param("userId", userId)
			.param("size", size)
			.param("offset", offset)
			.query(this::map)
			.list();
	}

	public Optional<NotificationResponse> findForUser(UUID userId, UUID id) {
		return jdbc.sql(SELECT + "AND n.id = :id")
			.param("userId", userId)
			.param("id", id)
			.query(this::map)
			.optional();
	}

	public long count(UUID userId) {
		return jdbc.sql("SELECT count(*) FROM notification WHERE user_id = :userId")
			.param("userId", userId)
			.query(Long.class)
			.single();
	}

	public long unreadCount(UUID userId) {
		return jdbc.sql("SELECT count(*) FROM notification WHERE user_id = :userId AND read_at IS NULL")
			.param("userId", userId)
			.query(Long.class)
			.single();
	}

	public boolean exists(UUID userId, UUID id) {
		return jdbc.sql("SELECT EXISTS (SELECT 1 FROM notification WHERE id = :id AND user_id = :userId)")
			.param("id", id)
			.param("userId", userId)
			.query(Boolean.class)
			.single();
	}

	/** Returns 0 when the row is already read or is not this user's. */
	public int markRead(UUID userId, UUID id, Instant readAt) {
		return jdbc.sql("""
				UPDATE notification SET read_at = :readAt
				WHERE id = :id AND user_id = :userId AND read_at IS NULL
				""")
			.param("readAt", Timestamp.from(readAt))
			.param("id", id)
			.param("userId", userId)
			.update();
	}

	public int markAllRead(UUID userId, Instant readAt) {
		return jdbc.sql("UPDATE notification SET read_at = :readAt WHERE user_id = :userId AND read_at IS NULL")
			.param("readAt", Timestamp.from(readAt))
			.param("userId", userId)
			.update();
	}

	public int deleteCreatedBefore(Instant cutoff) {
		return jdbc.sql("DELETE FROM notification WHERE created_at < :cutoff")
			.param("cutoff", Timestamp.from(cutoff))
			.update();
	}

	private NotificationResponse map(ResultSet rs, int row) throws SQLException {
		Timestamp readAt = rs.getTimestamp("read_at");
		return new NotificationResponse(rs.getObject("id", UUID.class), NotificationType.valueOf(rs.getString("type")),
				json.readValue(rs.getString("payload"), NotificationPayload.class),
				new RelatedUserResponse(rs.getObject("related_id", UUID.class), rs.getString("first_name"),
						rs.getString("last_name")),
				rs.getTimestamp("created_at").toInstant(), readAt == null ? null : readAt.toInstant(),
				rs.getBoolean("available"));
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
