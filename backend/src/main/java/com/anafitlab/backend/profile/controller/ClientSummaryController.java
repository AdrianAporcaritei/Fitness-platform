package com.anafitlab.backend.profile.controller;

import java.util.UUID;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RestController;

import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.profile.dto.ClientSummaryResponse;
import com.anafitlab.backend.profile.service.ClientSummaryService;

@RestController
class ClientSummaryController {

	private final ClientSummaryService summaries;

	ClientSummaryController(ClientSummaryService summaries) {
		this.summaries = summaries;
	}

	@GetMapping("/clients/{clientId}")
	ClientSummaryResponse get(CurrentUser current, @PathVariable UUID clientId) {
		return summaries.get(current, clientId);
	}

}
