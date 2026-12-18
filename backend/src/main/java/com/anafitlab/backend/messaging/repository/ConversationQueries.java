package com.anafitlab.backend.messaging.repository;

import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;
import java.sql.Timestamp;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.messaging.entity.Message;
import com.anafitlab.backend.messaging.service.ConversationRow;

/** Hand-written queries (the history page is a native query so the row-value cursor stays readable) for the conversation list and message history. */
@Repository
public class ConversationQueries {

	private final NamedParameterJdbcTemplate jdbc;

	@PersistenceContext
	private EntityManager em;

	ConversationQueries(NamedParameterJdbcTemplate jdbc) {
		this.jdbc = jdbc;
	}

	/** The user's ACTIVE/PAUSED relationships plus ENDED ones with at least one message; one query. */
	public List<ConversationRow> forUser(UUID userId) {
		return jdbc.query("""
				SELECT c.id, c.coach_id, c.client_id, c.status, c.started_at, c.ended_at,
				       last.body AS last_body, last.sent_at AS last_sent_at, last.sender_id AS last_sender_id,
				       (SELECT count(*) FROM message u
				         WHERE u.coach_client_id = c.id AND u.sender_id <> :userId AND u.read_at IS NULL) AS unread_count
				FROM coach_client c
				LEFT JOIN LATERAL (
				    SELECT m.body, m.sent_at, m.sender_id FROM message m
				    WHERE m.coach_client_id = c.id
				    ORDER BY m.sent_at DESC, m.id DESC LIMIT 1
				) last ON true
				WHERE (c.coach_id = :userId OR c.client_id = :userId)
				  AND (c.status IN ('ACTIVE', 'PAUSED') OR (c.status = 'ENDED' AND last.sent_at IS NOT NULL))
				ORDER BY last.sent_at DESC NULLS LAST, c.id
				""", new MapSqlParameterSource("userId", userId), (rs, n) -> new ConversationRow(
				rs.getObject("id", UUID.class), rs.getObject("coach_id", UUID.class),
				rs.getObject("client_id", UUID.class), RelationshipStatus.valueOf(rs.getString("status")),
				instant(rs.getTimestamp("started_at")), instant(rs.getTimestamp("ended_at")),
				rs.getString("last_body"), instant(rs.getTimestamp("last_sent_at")),
				rs.getObject("last_sender_id", UUID.class), rs.getLong("unread_count")));
	}

	/** Newest first by (sent_at, id); with a cursor, only messages strictly older than it. */
	@SuppressWarnings("unchecked")
	public List<Message> page(UUID coachClientId, Instant beforeSentAt, UUID beforeId, int limit) {
		boolean cursor = beforeSentAt != null && beforeId != null;
		var query = em.createNativeQuery("SELECT * FROM message WHERE coach_client_id = :cc"
				+ (cursor ? " AND (sent_at, id) < (:beforeSentAt, :beforeId)" : "")
				+ " ORDER BY sent_at DESC, id DESC LIMIT :limit", Message.class)
				.setParameter("cc", coachClientId).setParameter("limit", limit);
		if (cursor) {
			query.setParameter("beforeSentAt", beforeSentAt).setParameter("beforeId", beforeId);
		}
		return query.getResultList();
	}

	private static Instant instant(Timestamp t) {
		return t == null ? null : t.toInstant();
	}

}
