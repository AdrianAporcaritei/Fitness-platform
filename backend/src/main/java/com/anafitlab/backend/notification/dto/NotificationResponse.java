package com.anafitlab.backend.notification.dto;

import java.time.Instant;
import java.util.UUID;

/** {@code available} is false when the target was deleted or the user no longer has access to it. */
public record NotificationResponse(UUID id, NotificationType type, NotificationPayload payload,
		RelatedUserResponse relatedUser, Instant createdAt, Instant readAt, boolean available) {
}
