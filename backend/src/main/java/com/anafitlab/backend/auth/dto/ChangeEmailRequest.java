package com.anafitlab.backend.auth.dto;

import com.anafitlab.backend.auth.util.EmailNormalizer;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record ChangeEmailRequest(
		@NotBlank(message = "REQUIRED") @Email(message = "INVALID_EMAIL") @Size(max = 254, message = "TOO_LONG") String newEmail,
		@NotBlank(message = "REQUIRED") @Size(max = 200, message = "TOO_LONG") String currentPassword) {

	/** Surrounding whitespace and case in the email are not significant, so they are dropped before validation. */
	public ChangeEmailRequest {
		newEmail = EmailNormalizer.normalize(newEmail);
	}

}
