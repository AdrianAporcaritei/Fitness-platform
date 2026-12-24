package com.anafitlab.backend.admin.dto;

import java.util.List;

public record BackupCodeList(List<String> backupCodes) {

	/** Leaves the secrets out, so they cannot reach a log. */
	@Override
	public String toString() {
		return "BackupCodeList[]";
	}

}
