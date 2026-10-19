package com.anafitlab.backend.profile.dto;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;

import com.anafitlab.backend.profile.entity.ActivityLevel;
import com.anafitlab.backend.profile.entity.BmrFormula;
import com.anafitlab.backend.profile.entity.ClientProfile;
import com.anafitlab.backend.profile.entity.DietaryPreference;
import com.anafitlab.backend.profile.entity.Sex;

public record ClientProfileResponse(LocalDate birthDate, Sex sex, BigDecimal heightCm, ActivityLevel activityLevel,
		BmrFormula bmrFormula, DietaryPreference dietaryPreference, Instant updatedAt) {

	public static ClientProfileResponse from(ClientProfile p) {
		return new ClientProfileResponse(p.getBirthDate(), p.getSex(), p.getHeightCm(), p.getActivityLevel(),
				p.getBmrFormula(), p.getDietaryPreference(), p.getUpdatedAt());
	}

}
