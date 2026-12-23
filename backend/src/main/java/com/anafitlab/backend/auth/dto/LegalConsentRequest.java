package com.anafitlab.backend.auth.dto;

import jakarta.validation.constraints.NotBlank;

/** The boxes ticked for one version of the legal texts. */
public record LegalConsentRequest(@NotBlank(message = "REQUIRED") String version, boolean terms, boolean healthData) {
}
