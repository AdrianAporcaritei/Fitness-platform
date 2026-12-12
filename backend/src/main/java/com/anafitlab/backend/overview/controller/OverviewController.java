package com.anafitlab.backend.overview.controller;

import java.time.LocalDate;
import java.util.UUID;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import com.anafitlab.backend.common.error.RequestLocaleResolver;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.overview.dto.ClientOverviewResponse;
import com.anafitlab.backend.overview.service.ClientOverviewService;

import jakarta.servlet.http.HttpServletRequest;

/** The client overview: one day and its week, read-only. */
@RestController
class OverviewController {

	private final ClientOverviewService overview;

	private final RequestLocaleResolver localeResolver;

	OverviewController(ClientOverviewService overview, RequestLocaleResolver localeResolver) {
		this.overview = overview;
		this.localeResolver = localeResolver;
	}

	@GetMapping("/clients/{clientId}/overview")
	ClientOverviewResponse get(CurrentUser current, @PathVariable UUID clientId,
			@RequestParam(required = false) LocalDate date, HttpServletRequest request) {
		return overview.overview(current, clientId, date, localeResolver.resolveContentLanguage(request).getLanguage());
	}

}
