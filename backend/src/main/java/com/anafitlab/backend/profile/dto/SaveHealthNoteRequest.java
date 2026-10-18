package com.anafitlab.backend.profile.dto;

import java.time.LocalDate;

import com.anafitlab.backend.profile.entity.HealthNoteType;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record SaveHealthNoteRequest(@NotNull(message = "REQUIRED") HealthNoteType type,
		@NotBlank(message = "REQUIRED") @Size(max = 500, message = "TOO_LONG") String description,
		LocalDate sinceDate) {
}
