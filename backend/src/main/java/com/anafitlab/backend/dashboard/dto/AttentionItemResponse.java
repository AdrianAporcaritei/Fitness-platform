package com.anafitlab.backend.dashboard.dto;

import java.util.List;
import java.util.UUID;

/** id is the client's user id, or the invitation id. */
public record AttentionItemResponse(AttentionItemKind kind, UUID id, String name, String avatar,
		List<AttentionReasonResponse> reasons) {

	/** An item without an avatar, such as an invitation. */
	public AttentionItemResponse(AttentionItemKind kind, UUID id, String name, List<AttentionReasonResponse> reasons) {
		this(kind, id, name, null, reasons);
	}

}
