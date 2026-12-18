package com.anafitlab.backend.messaging.service;

import java.time.Instant;
import java.util.UUID;

import com.anafitlab.backend.client.entity.RelationshipStatus;

/** One conversation (a coach_client row) with its latest message and the caller's unread count. */
public record ConversationRow(UUID id, UUID coachId, UUID clientId, RelationshipStatus status, Instant startedAt,
		Instant endedAt, String lastBody, Instant lastSentAt, UUID lastSenderId, long unreadCount) {
}
