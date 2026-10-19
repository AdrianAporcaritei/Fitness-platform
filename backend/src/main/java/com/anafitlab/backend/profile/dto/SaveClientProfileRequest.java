package com.anafitlab.backend.profile.dto;

import java.math.BigDecimal;
import java.time.LocalDate;

import com.anafitlab.backend.profile.entity.ActivityLevel;
import com.anafitlab.backend.profile.entity.BmrFormula;
import com.anafitlab.backend.profile.entity.DietaryPreference;
import com.anafitlab.backend.profile.entity.Sex;

import jakarta.validation.constraints.NotNull;

public record SaveClientProfileRequest(@NotNull(message = "REQUIRED") LocalDate birthDate,
		@NotNull(message = "REQUIRED") Sex sex, @NotNull(message = "REQUIRED") BigDecimal heightCm,
		@NotNull(message = "REQUIRED") ActivityLevel activityLevel, DietaryPreference dietaryPreference,
		BmrFormula bmrFormula) {
}
