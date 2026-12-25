package com.anafitlab.backend.profile.dto;

import java.util.UUID;

import com.anafitlab.backend.client.entity.RelationshipStatus;

public record ClientSummaryResponse(UUID id, String firstName, String lastName, String avatar, String email,
		RelationshipStatus relationshipStatus, boolean canWrite) {
}
