package com.anafitlab.backend.messaging.dto;

import java.time.Instant;

/** A conversation's latest message. */
public record MessagePreviewResponse(String body, Instant sentAt, boolean mine) {
}
