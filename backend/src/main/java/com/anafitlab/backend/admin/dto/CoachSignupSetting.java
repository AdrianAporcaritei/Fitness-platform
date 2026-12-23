package com.anafitlab.backend.admin.dto;

import jakarta.validation.constraints.NotNull;

public record CoachSignupSetting(@NotNull(message = "REQUIRED") Boolean enabled) {
}
