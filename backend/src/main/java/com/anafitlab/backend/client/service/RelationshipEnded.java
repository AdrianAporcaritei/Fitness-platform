package com.anafitlab.backend.client.service;

import java.util.UUID;

/**
 * Published inside the transaction that moves a relationship to ENDED, so that other features can close what that
 * coach left open for the client. Listen synchronously.
 */
public record RelationshipEnded(UUID coachId, UUID clientId) {
}
