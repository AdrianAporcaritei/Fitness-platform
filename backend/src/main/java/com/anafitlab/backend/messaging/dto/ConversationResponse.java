package com.anafitlab.backend.messaging.dto;

import java.time.Instant;
import java.util.UUID;

import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.profile.dto.AuthorResponse;

/** One coach-client relationship seen as a chat; {@code id} is the coach_client id. */
public record ConversationResponse(UUID id, UUID clientId, AuthorResponse other, RelationshipStatus status,
		Instant startedAt, Instant endedAt, MessagePreviewResponse lastMessage, int unreadCount, boolean canSend) {
}
