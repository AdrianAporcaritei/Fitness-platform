package com.anafitlab.backend.profile.service;

import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.repository.AppUserRepository;
import com.anafitlab.backend.client.service.ClientAccessPolicy;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.profile.dto.ClientSummaryResponse;

@Service
public class ClientSummaryService {

	private final ClientAccessPolicy policy;
	private final AppUserRepository users;

	ClientSummaryService(ClientAccessPolicy policy, AppUserRepository users) {
		this.policy = policy;
		this.users = users;
	}

	@Transactional(readOnly = true)
	public ClientSummaryResponse get(CurrentUser current, UUID clientId) {
		policy.requireReadAccess(current, clientId);
		AppUser client = users.findById(clientId).filter(u -> u.getRole() == Role.CLIENT)
				.orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "CLIENT_NOT_FOUND"));
		return new ClientSummaryResponse(client.getId(), client.getFirstName(), client.getLastName(),
				client.getAvatar(), client.getEmail(), policy.relationshipStatus(current, clientId).orElse(null),
				policy.canWrite(current, clientId));
	}

}
