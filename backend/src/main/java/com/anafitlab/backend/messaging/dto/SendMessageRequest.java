package com.anafitlab.backend.messaging.dto;

/** The body is trimmed and its length checked in the service (1-2000 code points after trimming). */
public record SendMessageRequest(String body) {
}
