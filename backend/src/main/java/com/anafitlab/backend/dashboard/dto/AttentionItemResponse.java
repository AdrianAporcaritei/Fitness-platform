package com.anafitlab.backend.dashboard.dto;

import java.util.List;
import java.util.UUID;

/** id is the client's user id, or the invitation id. */
public record AttentionItemResponse(AttentionItemKind kind, UUID id, String name,
		List<AttentionReasonResponse> reasons) {
}
