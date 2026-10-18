package com.anafitlab.backend.profile.service;

import java.util.Collection;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

import org.springframework.stereotype.Component;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.repository.AppUserRepository;
import com.anafitlab.backend.profile.dto.AuthorResponse;

/** Resolves the authors of profile entries in one query. */
@Component
public class AuthorLookup {

	private final AppUserRepository users;

	AuthorLookup(AppUserRepository users) {
		this.users = users;
	}

	/** Ids that are null or no longer exist (deleted accounts) are absent from the result. */
	public Map<UUID, AuthorResponse> byIds(Collection<UUID> ids) {
		Set<UUID> wanted = new HashSet<>(ids);
		wanted.remove(null);
		Map<UUID, AuthorResponse> authors = new HashMap<>();
		if (wanted.isEmpty()) {
			return authors;
		}
		for (AppUser user : users.findAllById(wanted)) {
			authors.put(user.getId(), AuthorResponse.from(user));
		}
		return authors;
	}

}
