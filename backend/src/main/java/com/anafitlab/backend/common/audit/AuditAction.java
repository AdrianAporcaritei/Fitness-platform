package com.anafitlab.backend.common.audit;

/** What happened. Stored by name in audit_log.action. */
public enum AuditAction {

	CREATE, UPDATE, DELETE, LOGIN, LOGIN_FAILED, ACCESS_MEDICAL_INFO

}
