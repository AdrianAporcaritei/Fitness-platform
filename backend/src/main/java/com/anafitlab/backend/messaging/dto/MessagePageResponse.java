package com.anafitlab.backend.messaging.dto;

import java.util.List;

/** Cursor page, newest first; {@code hasMore} when older messages exist. */
public record MessagePageResponse(List<MessageResponse> items, boolean hasMore) {
}
