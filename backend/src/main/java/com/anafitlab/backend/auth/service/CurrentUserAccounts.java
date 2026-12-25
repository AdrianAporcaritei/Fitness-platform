package com.anafitlab.backend.auth.service;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.repository.AppUserRepository;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.security.CurrentUser;

/** Loads the caller's account. A valid token can outlive its user, which is a 401, never a 500. */
@Component
public class CurrentUserAccounts {

	private final AppUserRepository users;

	CurrentUserAccounts(AppUserRepository users) {
		this.users = users;
	}

	public AppUser require(CurrentUser current) {
		return users.findById(current.id()).orElseThrow(CurrentUserAccounts::unauthorized);
	}

	/**
	 * Locks the user row until the transaction ends, so what the caller checks (password, email) cannot change before
	 * it commits. Must be the first read of the user in the transaction: one already loaded would stay as it was then.
	 */
	AppUser requireForUpdate(CurrentUser current) {
		return users.findForUpdateById(current.id()).orElseThrow(CurrentUserAccounts::unauthorized);
	}

	private static ApiException unauthorized() {
		return new ApiException(HttpStatus.UNAUTHORIZED, "UNAUTHORIZED");
	}

}
