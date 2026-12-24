package com.anafitlab.backend.auth.dto;

import com.anafitlab.backend.auth.util.EmailNormalizer;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record LoginRequest(
		@NotBlank(message = "REQUIRED") @Size(max = 254, message = "TOO_LONG") String email,
		@NotBlank(message = "REQUIRED") @Size(max = 200, message = "TOO_LONG") String password,
		@Size(max = 20, message = "TOO_LONG") String code) {

	public LoginRequest {
		email = EmailNormalizer.normalize(email);
	}

	/** A sign-in without a two-factor code. */
	public LoginRequest(String email, String password) {
		this(email, password, null);
	}

	/** Leaves the secrets out, so they cannot reach a log. */
	@Override
	public String toString() {
		return "LoginRequest[]";
	}

}
