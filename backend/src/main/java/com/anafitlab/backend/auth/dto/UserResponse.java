package com.anafitlab.backend.auth.dto;

import java.util.UUID;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;

public record UserResponse(UUID id, String email, Role role, UserStatus status, String firstName, String lastName,
		String locale, String timezone, String avatar, boolean consentRequired) {

	public static UserResponse from(AppUser user, boolean consentRequired) {
		return new UserResponse(user.getId(), user.getEmail(), user.getRole(), user.getStatus(), user.getFirstName(),
				user.getLastName(), user.getLocale(), user.getTimezone(), user.getAvatar(),
				consentRequired);
	}

}
