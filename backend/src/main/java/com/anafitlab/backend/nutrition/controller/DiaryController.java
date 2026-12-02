package com.anafitlab.backend.nutrition.controller;

import java.time.LocalDate;
import java.util.UUID;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import com.anafitlab.backend.common.error.RequestLocaleResolver;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.nutrition.dto.DiaryDayResponse;
import com.anafitlab.backend.nutrition.dto.DiaryRangeResponse;
import com.anafitlab.backend.nutrition.service.DiaryService;

import jakarta.servlet.http.HttpServletRequest;

/** The food diary: read for the client and their coach. */
@RestController
class DiaryController {

	private final DiaryService diary;

	private final RequestLocaleResolver localeResolver;

	DiaryController(DiaryService diary, RequestLocaleResolver localeResolver) {
		this.diary = diary;
		this.localeResolver = localeResolver;
	}

	@GetMapping("/clients/{clientId}/diary/{date}")
	DiaryDayResponse day(CurrentUser current, @PathVariable UUID clientId, @PathVariable LocalDate date,
			HttpServletRequest request) {
		return diary.day(current, clientId, date, localeResolver.resolveContentLanguage(request).getLanguage());
	}

	@GetMapping("/clients/{clientId}/diary")
	DiaryRangeResponse range(CurrentUser current, @PathVariable UUID clientId,
			@RequestParam(required = false) LocalDate from, @RequestParam(required = false) LocalDate to) {
		return diary.range(current, clientId, from, to);
	}

}
