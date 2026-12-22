package com.anafitlab.backend.notification.service;

import java.util.UUID;

/** Some of the user's notifications became read. Listen after commit. */
public record NotificationsRead(UUID userId) {
}
