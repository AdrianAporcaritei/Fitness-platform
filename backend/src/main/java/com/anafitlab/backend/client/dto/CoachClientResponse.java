package com.anafitlab.backend.client.dto;

import java.time.Instant;
import java.util.UUID;

import com.anafitlab.backend.client.entity.RelationshipStatus;

public record CoachClientResponse(UUID clientId, String firstName, String lastName, String avatar, String email,
		RelationshipStatus status, Instant startedAt) {
}
