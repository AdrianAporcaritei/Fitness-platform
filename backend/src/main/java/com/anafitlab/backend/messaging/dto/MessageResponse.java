package com.anafitlab.backend.messaging.dto;

import java.time.Instant;
import java.util.UUID;

import com.anafitlab.backend.messaging.entity.Message;

/** One message as the viewer sees it: {@code mine} is true when the viewer sent it. */
public record MessageResponse(UUID id, UUID senderId, boolean mine, String body, Instant sentAt, Instant readAt) {

	public static MessageResponse from(Message message, UUID viewerId) {
		return new MessageResponse(message.getId(), message.getSenderId(), message.getSenderId().equals(viewerId),
				message.getBody(), message.getSentAt(), message.getReadAt());
	}

}
