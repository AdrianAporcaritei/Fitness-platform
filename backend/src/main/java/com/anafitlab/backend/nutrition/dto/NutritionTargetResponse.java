package com.anafitlab.backend.nutrition.dto;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;

import com.anafitlab.backend.nutrition.entity.NutritionTarget;
import com.anafitlab.backend.nutrition.entity.TargetOrigin;
import com.anafitlab.backend.profile.dto.AuthorResponse;

/** A saved target. {@code setBy} is null after its coach's account was deleted; {@code calculation} for a hand-typed one. */
public record NutritionTargetResponse(UUID id, LocalDate validFrom, LocalDate validTo, int kcal, BigDecimal proteinG,
		BigDecimal carbsG, BigDecimal fatG, TargetOrigin origin, AuthorResponse setBy, Instant createdAt,
		NutritionCalculationResponse calculation) {

	public static NutritionTargetResponse from(NutritionTarget target, AuthorResponse setBy,
			NutritionCalculationResponse calculation) {
		return new NutritionTargetResponse(target.getId(), target.getValidFrom(), target.getValidTo(),
				target.getKcal(), target.getProteinG(), target.getCarbsG(), target.getFatG(), target.getOrigin(), setBy,
				target.getCreatedAt(), calculation);
	}

}
