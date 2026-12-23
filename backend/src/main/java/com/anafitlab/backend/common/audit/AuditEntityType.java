package com.anafitlab.backend.common.audit;

/** The kind of row an audit entry is about; the stored value is the table name. */
public enum AuditEntityType {

	APP_USER("app_user"), CLIENT_PROFILE("client_profile"), MEDICAL_INFO("medical_info"), GOAL("goal"),
	PROGRESS_MEASUREMENT("progress_measurement"), COACH_CLIENT("coach_client"),
	APP_SETTING("app_setting");

	private final String table;

	AuditEntityType(String table) {
		this.table = table;
	}

	public String table() {
		return table;
	}

}
