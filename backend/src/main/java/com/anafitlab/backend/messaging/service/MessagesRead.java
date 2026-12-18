package com.anafitlab.backend.messaging.service;

import java.time.Instant;
import java.util.UUID;

/** Published when a read marked at least one message; {@code otherId} is the person whose messages were read. */
public record MessagesRead(UUID conversationId, UUID readerId, UUID otherId, Instant readAt) {
}
