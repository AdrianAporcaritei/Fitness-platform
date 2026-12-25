package com.anafitlab.backend.auth.dto;

import java.util.UUID;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;

public record UserResponse(UUID id, String email, Role role, UserStatus status, String firstName, String lastName,
		String locale, String timezone, String avatar, String pendingEmail,
		boolean consentRequired) {

	/** @param pendingEmail the new email waiting for confirmation, or null */
	public static UserResponse from(AppUser user, String pendingEmail, boolean consentRequired) {
		return new UserResponse(user.getId(), user.getEmail(), user.getRole(), user.getStatus(), user.getFirstName(),
				user.getLastName(), user.getLocale(), user.getTimezone(), user.getAvatar(), pendingEmail,
				consentRequired);
	}

}
