package com.anafitlab.backend.profile.dto;

import java.time.LocalDate;

import com.anafitlab.backend.profile.entity.HealthNoteType;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

public record SaveHealthNoteRequest(@NotNull(message = "REQUIRED") HealthNoteType type,
		@NotBlank(message = "REQUIRED") String description,
		LocalDate sinceDate) {
}
