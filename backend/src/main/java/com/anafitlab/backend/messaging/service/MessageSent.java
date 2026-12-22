package com.anafitlab.backend.messaging.service;

import java.util.UUID;

import com.anafitlab.backend.messaging.entity.Message;

/** Published inside the sending transaction; listeners push it to both people after commit. */
public record MessageSent(UUID conversationId, UUID coachId, UUID clientId, Message message) {
}
