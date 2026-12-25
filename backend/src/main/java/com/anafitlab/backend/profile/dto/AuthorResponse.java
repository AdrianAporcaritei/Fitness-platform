package com.anafitlab.backend.profile.dto;

import java.util.UUID;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;

/** Who wrote a profile entry (health note or goal). */
public record AuthorResponse(UUID id, String firstName, String lastName, String avatar, Role role) {

	public static AuthorResponse from(AppUser user) {
		return new AuthorResponse(user.getId(), user.getFirstName(), user.getLastName(), user.getAvatar(),
				user.getRole());
	}

}
