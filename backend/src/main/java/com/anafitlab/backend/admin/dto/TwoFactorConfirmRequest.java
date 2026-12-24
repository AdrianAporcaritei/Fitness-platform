package com.anafitlab.backend.admin.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record TwoFactorConfirmRequest(
		@NotBlank(message = "REQUIRED") @Size(max = 50, message = "TOO_LONG") String code,
		@NotBlank(message = "REQUIRED") String refreshToken) {

	/** Leaves the secrets out, so they cannot reach a log. */
	@Override
	public String toString() {
		return "TwoFactorConfirmRequest[]";
	}

}
