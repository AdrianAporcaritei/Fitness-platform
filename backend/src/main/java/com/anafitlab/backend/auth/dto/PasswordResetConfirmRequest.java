package com.anafitlab.backend.auth.dto;

import com.anafitlab.backend.common.validation.ValidPassword;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record PasswordResetConfirmRequest(@NotBlank(message = "REQUIRED") String token,
		@NotBlank(message = "REQUIRED") @ValidPassword String newPassword,
		@Size(max = 20, message = "TOO_LONG") String code) {

	/** Leaves the secrets out, so they cannot reach a log. */
	@Override
	public String toString() {
		return "PasswordResetConfirmRequest[]";
	}

}
