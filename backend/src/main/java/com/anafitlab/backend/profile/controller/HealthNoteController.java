package com.anafitlab.backend.profile.controller;

import java.util.List;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.profile.dto.ChangeHealthNoteActiveRequest;
import com.anafitlab.backend.profile.dto.HealthNoteResponse;
import com.anafitlab.backend.profile.dto.SaveHealthNoteRequest;
import com.anafitlab.backend.profile.service.HealthNoteService;

import jakarta.validation.Valid;

@RestController
class HealthNoteController {

	private final HealthNoteService notes;

	HealthNoteController(HealthNoteService notes) {
		this.notes = notes;
	}

	@GetMapping("/clients/{clientId}/health-notes")
	List<HealthNoteResponse> list(CurrentUser current, @PathVariable UUID clientId) {
		return notes.list(current, clientId);
	}

	@PostMapping("/clients/{clientId}/health-notes")
	@ResponseStatus(HttpStatus.CREATED)
	HealthNoteResponse create(CurrentUser current, @PathVariable UUID clientId,
			@Valid @RequestBody SaveHealthNoteRequest request) {
		return notes.create(current, clientId, request);
	}

	@PutMapping("/clients/{clientId}/health-notes/{id}")
	HealthNoteResponse update(CurrentUser current, @PathVariable UUID clientId, @PathVariable UUID id,
			@Valid @RequestBody SaveHealthNoteRequest request) {
		return notes.update(current, clientId, id, request);
	}

	@PatchMapping("/clients/{clientId}/health-notes/{id}")
	HealthNoteResponse changeActive(CurrentUser current, @PathVariable UUID clientId, @PathVariable UUID id,
			@Valid @RequestBody ChangeHealthNoteActiveRequest request) {
		return notes.setActive(current, clientId, id, request.active());
	}

}
