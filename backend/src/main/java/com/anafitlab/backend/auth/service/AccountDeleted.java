package com.anafitlab.backend.auth.service;

import java.util.UUID;

/**
 * Published inside the deleting transaction; listen AFTER_COMMIT. coachId and conversationId are null when the
 * client had no ACTIVE or PAUSED relationship.
 */
public record AccountDeleted(UUID userId, UUID coachId, UUID conversationId) {
}
