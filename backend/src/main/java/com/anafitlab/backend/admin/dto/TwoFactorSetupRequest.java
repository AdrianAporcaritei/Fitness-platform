package com.anafitlab.backend.admin.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record TwoFactorSetupRequest(
		@NotBlank(message = "REQUIRED") @Size(max = 200, message = "TOO_LONG") String password) {

	/** Leaves the secrets out, so they cannot reach a log. */
	@Override
	public String toString() {
		return "TwoFactorSetupRequest[]";
	}

}
