package com.anafitlab.backend.auth.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record DeleteAccountRequest(
		@NotBlank(message = "REQUIRED") @Size(max = 200, message = "TOO_LONG") String password) {
}
