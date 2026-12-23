package com.anafitlab.backend.admin.dto;

import java.util.UUID;

import com.anafitlab.backend.client.entity.RelationshipStatus;

/** A client's coach through an ACTIVE or PAUSED relationship. */
public record AdminCurrentCoach(UUID id, String firstName, String lastName, RelationshipStatus relationshipStatus) {
}
