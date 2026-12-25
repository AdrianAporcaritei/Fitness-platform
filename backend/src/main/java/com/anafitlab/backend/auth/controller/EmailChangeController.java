package com.anafitlab.backend.auth.controller;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import com.anafitlab.backend.auth.dto.ChangeEmailRequest;
import com.anafitlab.backend.auth.dto.ConfirmEmailChangeRequest;
import com.anafitlab.backend.auth.service.EmailChangeService;
import com.anafitlab.backend.common.security.CurrentUser;

import jakarta.validation.Valid;

@RestController
class EmailChangeController {

	private final EmailChangeService emailChanges;

	EmailChangeController(EmailChangeService emailChanges) {
		this.emailChanges = emailChanges;
	}

	@PostMapping("/me/email-change")
	@ResponseStatus(HttpStatus.NO_CONTENT)
	void request(CurrentUser current, @Valid @RequestBody ChangeEmailRequest request) {
		emailChanges.request(current, request);
	}

	@PostMapping("/me/email-change/resend")
	@ResponseStatus(HttpStatus.NO_CONTENT)
	void resend(CurrentUser current) {
		emailChanges.resend(current);
	}

	@DeleteMapping("/me/email-change")
	@ResponseStatus(HttpStatus.NO_CONTENT)
	void cancel(CurrentUser current) {
		emailChanges.cancel(current);
	}

	@PostMapping("/auth/confirm-email-change")
	@ResponseStatus(HttpStatus.NO_CONTENT)
	void confirm(@Valid @RequestBody ConfirmEmailChangeRequest request) {
		emailChanges.confirm(request.token());
	}

}
