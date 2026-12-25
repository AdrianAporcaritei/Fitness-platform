package com.anafitlab.backend.client.dto;

import java.time.Instant;
import java.util.UUID;


/** A row of the coach's client list: the invitation id for INVITED rows, otherwise the client's user id. */
public record ClientListItem(UUID id, String name, String email, String avatar, ClientListStatus status,
		Instant invitedAt, Instant invitationExpiresAt, boolean invitationExpired) {
}
