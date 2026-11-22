package com.anafitlab.backend.nutrition.service;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.Period;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.client.service.ClientAccessPolicy;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.nutrition.dto.NutritionCalculationRequest;
import com.anafitlab.backend.nutrition.dto.NutritionCalculationResponse;
import com.anafitlab.backend.profile.entity.BmrFormula;
import com.anafitlab.backend.profile.entity.ClientProfile;
import com.anafitlab.backend.profile.entity.GoalStatus;
import com.anafitlab.backend.profile.entity.ProgressMeasurement;
import com.anafitlab.backend.profile.repository.ClientProfileRepository;
import com.anafitlab.backend.profile.repository.GoalRepository;
import com.anafitlab.backend.profile.repository.ProgressMeasurementRepository;
import com.anafitlab.backend.profile.service.ClientToday;

@Service
public class NutritionTargetService {

	static final BigDecimal DEFAULT_PROTEIN_G_PER_KG = new BigDecimal("1.8");
	static final BigDecimal DEFAULT_FAT_G_PER_KG = new BigDecimal("0.8");

	private final ClientAccessPolicy policy;
	private final ClientProfileRepository profiles;
	private final ProgressMeasurementRepository measurements;
	private final GoalRepository goals;
	private final ClientToday clientToday;

	NutritionTargetService(ClientAccessPolicy policy, ClientProfileRepository profiles,
			ProgressMeasurementRepository measurements, GoalRepository goals, ClientToday clientToday) {
		this.policy = policy;
		this.profiles = profiles;
		this.measurements = measurements;
		this.goals = goals;
		this.clientToday = clientToday;
	}

	/** Calculates a target for the client without saving anything. */
	@Transactional(readOnly = true)
	public NutritionCalculationResponse preview(CurrentUser caller, UUID clientId, NutritionCalculationRequest params) {
		requireCoachWriteAccess(caller, clientId);
		TargetInputs inputs = inputs(clientId, clientToday.of(clientId), params);
		CalculationResult result = NutritionCalculator.calculate(inputs.input());
		return NutritionCalculationResponse.from(inputs.input().formula(), inputs, result);
	}

	/**
	 * Loads the client's data as of {@code today} and fills in the default parameters. Missing data answers 409,
	 * checked in order: {@code PROFILE_REQUIRED}, {@code WEIGHT_REQUIRED}, {@code BODY_FAT_REQUIRED}.
	 */
	public TargetInputs inputs(UUID clientId, LocalDate today, NutritionCalculationRequest params) {
		ClientProfile profile = profiles.findById(clientId).orElseThrow(() -> conflict("PROFILE_REQUIRED"));
		ProgressMeasurement weight = measurements
			.findFirstByClientIdAndWeightKgIsNotNullAndMeasuredOnLessThanEqualOrderByMeasuredOnDescCreatedAtDesc(
					clientId, today)
			.orElseThrow(() -> conflict("WEIGHT_REQUIRED"));
		BmrFormula formula = profile.getBmrFormula();
		ProgressMeasurement bodyFat = null;
		if (formula == BmrFormula.KATCH_MCARDLE || formula == BmrFormula.CUNNINGHAM) {
			bodyFat = measurements
				.findFirstByClientIdAndBodyFatPctIsNotNullAndMeasuredOnLessThanEqualOrderByMeasuredOnDescCreatedAtDesc(
						clientId, today)
				.orElseThrow(() -> conflict("BODY_FAT_REQUIRED"));
		}
		int adjustmentPct = params != null && params.adjustmentPct() != null ? params.adjustmentPct()
				: goalAdjustmentPct(clientId);
		BigDecimal protein = params != null && params.proteinGPerKg() != null ? params.proteinGPerKg()
				: DEFAULT_PROTEIN_G_PER_KG;
		BigDecimal fat = params != null && params.fatGPerKg() != null ? params.fatGPerKg() : DEFAULT_FAT_G_PER_KG;
		CalculationInput input = new CalculationInput(formula, profile.getSex(),
				Period.between(profile.getBirthDate(), today).getYears(), weight.getWeightKg(), profile.getHeightCm(),
				bodyFat == null ? null : bodyFat.getBodyFatPct(), profile.getActivityLevel(), adjustmentPct, protein,
				fat);
		return new TargetInputs(input, weight.getMeasuredOn(), bodyFat == null ? null : bodyFat.getMeasuredOn());
	}

	private int goalAdjustmentPct(UUID clientId) {
		return goals.findFirstByClientIdAndStatusOrderByCreatedAtDesc(clientId, GoalStatus.ACTIVE)
			.map(goal -> switch (goal.getType()) {
				case WEIGHT_LOSS -> -20;
				case MUSCLE_GAIN -> 10;
				case MAINTENANCE, PERFORMANCE, CUSTOM -> 0;
			})
			.orElse(0);
	}

	private void requireCoachWriteAccess(CurrentUser caller, UUID clientId) {
		policy.requireWriteAccess(caller, clientId);
		if (caller.role() != Role.COACH) {
			throw new AccessDeniedException("Only coaches set nutrition targets");
		}
	}

	private static ApiException conflict(String code) {
		return new ApiException(HttpStatus.CONFLICT, code);
	}

}
