package com.anafitlab.backend.auth.dto;

import jakarta.validation.constraints.NotBlank;

public record ConfirmEmailChangeRequest(@NotBlank(message = "REQUIRED") String token) {
}
