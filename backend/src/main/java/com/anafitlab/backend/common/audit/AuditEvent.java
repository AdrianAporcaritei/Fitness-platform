package com.anafitlab.backend.common.audit;

import java.util.List;
import java.util.Map;
import java.util.UUID;

/** One audit entry. Details hold only field names, codes or counts, never values. */
public record AuditEvent(AuditAction action, AuditEntityType entityType, UUID entityId, UUID subjectUserId,
		Map<String, Object> details) {

	public static AuditEvent created(AuditEntityType type, UUID entityId, UUID subject) {
		return new AuditEvent(AuditAction.CREATE, type, entityId, subject, null);
	}

	public static AuditEvent updated(AuditEntityType type, UUID entityId, UUID subject, List<String> fields) {
		return new AuditEvent(AuditAction.UPDATE, type, entityId, subject, Map.of("fields", fields));
	}

	public static AuditEvent deleted(AuditEntityType type, UUID entityId, UUID subject) {
		return new AuditEvent(AuditAction.DELETE, type, entityId, subject, null);
	}

	public static AuditEvent of(AuditAction action, AuditEntityType type, UUID entityId, UUID subject,
			Map<String, Object> details) {
		return new AuditEvent(action, type, entityId, subject, details);
	}

}
