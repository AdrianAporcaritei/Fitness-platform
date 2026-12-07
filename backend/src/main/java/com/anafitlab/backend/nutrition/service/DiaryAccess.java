package com.anafitlab.backend.nutrition.service;

import java.util.UUID;

import org.springframework.http.HttpStatus;

import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.security.CurrentUser;

/** Who may write a client's diary. */
final class DiaryAccess {

	private DiaryAccess() {
	}

	/** Only the client writes their diary: any other caller, a coach included, gets 404 CLIENT_NOT_FOUND. */
	static void requireClient(CurrentUser caller, UUID clientId) {
		if (caller.role() != Role.CLIENT || !caller.id().equals(clientId)) {
			throw new ApiException(HttpStatus.NOT_FOUND, "CLIENT_NOT_FOUND");
		}
	}

}
