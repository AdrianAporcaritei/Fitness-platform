package com.anafitlab.backend.nutrition.controller;

import java.time.LocalDate;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import com.anafitlab.backend.common.error.RequestLocaleResolver;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.nutrition.dto.DiaryDayResponse;
import com.anafitlab.backend.nutrition.dto.DiaryEntryPatchRequest;
import com.anafitlab.backend.nutrition.dto.DiaryEntryRequest;
import com.anafitlab.backend.nutrition.dto.DiaryNotesRequest;
import com.anafitlab.backend.nutrition.dto.DiaryRangeResponse;
import com.anafitlab.backend.nutrition.dto.MealEatenRequest;
import com.anafitlab.backend.nutrition.service.DiaryEatenService;
import com.anafitlab.backend.nutrition.service.DiaryEntryService;
import com.anafitlab.backend.nutrition.service.DiaryService;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;

/** The food diary: read for the client and their coach, written by the client only. */
@RestController
class DiaryController {

	private final DiaryService diary;

	private final DiaryEntryService writes;

	private final DiaryEatenService eaten;

	private final RequestLocaleResolver localeResolver;

	DiaryController(DiaryService diary, DiaryEntryService writes, DiaryEatenService eaten,
			RequestLocaleResolver localeResolver) {
		this.diary = diary;
		this.writes = writes;
		this.eaten = eaten;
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

	@PostMapping("/clients/{clientId}/diary/{date}/entries")
	@ResponseStatus(HttpStatus.CREATED)
	DiaryDayResponse add(CurrentUser current, @PathVariable UUID clientId, @PathVariable LocalDate date,
			@Valid @RequestBody DiaryEntryRequest body, HttpServletRequest request) {
		return writes.add(current, clientId, date, body, language(request));
	}

	@PatchMapping("/clients/{clientId}/diary/{date}/entries/{entryId}")
	DiaryDayResponse patch(CurrentUser current, @PathVariable UUID clientId, @PathVariable LocalDate date,
			@PathVariable UUID entryId, @Valid @RequestBody DiaryEntryPatchRequest body, HttpServletRequest request) {
		return writes.patch(current, clientId, date, entryId, body, language(request));
	}

	@DeleteMapping("/clients/{clientId}/diary/{date}/entries/{entryId}")
	DiaryDayResponse delete(CurrentUser current, @PathVariable UUID clientId, @PathVariable LocalDate date,
			@PathVariable UUID entryId, HttpServletRequest request) {
		return writes.delete(current, clientId, date, entryId, language(request));
	}

	@PutMapping("/clients/{clientId}/diary/{date}/notes")
	DiaryDayResponse saveNotes(CurrentUser current, @PathVariable UUID clientId, @PathVariable LocalDate date,
			@Valid @RequestBody DiaryNotesRequest body, HttpServletRequest request) {
		return writes.saveNotes(current, clientId, date, body.notes(), language(request));
	}

	@PutMapping("/clients/{clientId}/meal-days/{date}/meals/{mealId}/eaten")
	DiaryDayResponse setEaten(CurrentUser current, @PathVariable UUID clientId, @PathVariable LocalDate date,
			@PathVariable UUID mealId, @Valid @RequestBody MealEatenRequest body, HttpServletRequest request) {
		return eaten.set(current, clientId, date, mealId, body.eaten(), language(request));
	}

	private String language(HttpServletRequest request) {
		return localeResolver.resolveContentLanguage(request).getLanguage();
	}

}
