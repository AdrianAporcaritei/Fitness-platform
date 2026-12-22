package com.anafitlab.backend.notification.dto;

import java.util.UUID;

/** The other party of a notification, with the name they have now. */
public record RelatedUserResponse(UUID id, String firstName, String lastName) {
}
