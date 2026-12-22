package com.anafitlab.backend.notification.service;

import java.util.UUID;

/** A notification row was written or re-surfaced. Listen after commit. */
public record NotificationCreated(UUID userId, UUID notificationId) {
}
