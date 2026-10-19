package com.anafitlab.backend.profile.controller;

import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.profile.dto.ClientProfileResponse;
import com.anafitlab.backend.profile.dto.SaveClientProfileRequest;
import com.anafitlab.backend.profile.service.ClientProfileService;
import com.anafitlab.backend.profile.service.ClientProfileService.SaveResult;

import jakarta.validation.Valid;

@RestController
class ClientProfileController {

	private final ClientProfileService profiles;

	ClientProfileController(ClientProfileService profiles) {
		this.profiles = profiles;
	}

	@GetMapping("/clients/{clientId}/profile")
	ClientProfileResponse get(CurrentUser current, @PathVariable UUID clientId) {
		return profiles.get(current, clientId);
	}

	@PutMapping("/clients/{clientId}/profile")
	ResponseEntity<ClientProfileResponse> save(CurrentUser current, @PathVariable UUID clientId,
			@Valid @RequestBody SaveClientProfileRequest request) {
		SaveResult result = profiles.save(current, clientId, request);
		return ResponseEntity.status(result.created() ? HttpStatus.CREATED : HttpStatus.OK).body(result.body());
	}

}
