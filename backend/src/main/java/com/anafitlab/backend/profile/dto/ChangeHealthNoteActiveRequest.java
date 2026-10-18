package com.anafitlab.backend.profile.dto;

import jakarta.validation.constraints.NotNull;

public record ChangeHealthNoteActiveRequest(@NotNull(message = "REQUIRED") Boolean active) {
}
