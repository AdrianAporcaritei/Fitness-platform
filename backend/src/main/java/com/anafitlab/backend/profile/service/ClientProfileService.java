package com.anafitlab.backend.profile.service;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Clock;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.client.service.ClientAccessPolicy;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.error.FieldValidationException;
import com.anafitlab.backend.common.error.FieldValidationException.FieldViolation;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.profile.dto.ClientProfileResponse;
import com.anafitlab.backend.profile.dto.SaveClientProfileRequest;
import com.anafitlab.backend.profile.entity.BmrFormula;
import com.anafitlab.backend.profile.entity.ClientProfile;
import com.anafitlab.backend.profile.repository.ClientProfileRepository;

@Service
public class ClientProfileService {

	private static final BigDecimal MIN_HEIGHT = new BigDecimal("100.0");
	private static final BigDecimal MAX_HEIGHT = new BigDecimal("250.0");
	private static final int MIN_AGE = 14;
	private static final int MAX_AGE = 100;
	private static final BmrFormula DEFAULT_FORMULA = BmrFormula.MIFFLIN_ST_JEOR;

	/** The saved profile and whether this save created it. */
	public record SaveResult(ClientProfileResponse body, boolean created) {
	}

	private final ClientAccessPolicy policy;
	private final ClientProfileRepository profiles;
	private final Clock clock;

	ClientProfileService(ClientAccessPolicy policy, ClientProfileRepository profiles, Clock clock) {
		this.policy = policy;
		this.profiles = profiles;
		this.clock = clock;
	}

	@Transactional(readOnly = true)
	public ClientProfileResponse get(CurrentUser current, UUID clientId) {
		policy.requireReadAccess(current, clientId);
		return profiles.findById(clientId).map(ClientProfileResponse::from)
				.orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "CLIENT_PROFILE_NOT_FOUND"));
	}

	@Transactional
	public SaveResult save(CurrentUser current, UUID clientId, SaveClientProfileRequest request) {
		policy.requireWriteAccess(current, clientId);
		ClientProfile profile = profiles.findById(clientId).orElse(null);
		boolean created = profile == null;
		BmrFormula currentFormula = created ? DEFAULT_FORMULA : profile.getBmrFormula();
		BmrFormula formula = request.bmrFormula() == null ? currentFormula : request.bmrFormula();
		if (current.role() != Role.COACH && formula != currentFormula) {
			throw new ApiException(HttpStatus.FORBIDDEN, "BMR_FORMULA_COACH_ONLY");
		}
		BigDecimal height = request.heightCm().setScale(1, RoundingMode.HALF_UP);
		validate(request.birthDate(), request.heightCm());
		if (created) {
			profile = new ClientProfile();
			profile.setUserId(clientId);
		}
		profile.setBirthDate(request.birthDate());
		profile.setSex(request.sex());
		profile.setHeightCm(height);
		profile.setActivityLevel(request.activityLevel());
		profile.setDietaryPreference(request.dietaryPreference());
		profile.setBmrFormula(formula);
		return new SaveResult(ClientProfileResponse.from(profiles.saveAndFlush(profile)), created);
	}

	private void validate(LocalDate birthDate, BigDecimal height) {
		List<FieldViolation> errors = new ArrayList<>();
		LocalDate today = LocalDate.now(clock.withZone(ZoneOffset.UTC));
		if (birthDate.isAfter(today.minusYears(MIN_AGE)) || birthDate.isBefore(today.minusYears(MAX_AGE))) {
			errors.add(new FieldViolation("birthDate", "OUT_OF_RANGE"));
		}
		if (height.compareTo(MIN_HEIGHT) < 0 || height.compareTo(MAX_HEIGHT) > 0) {
			errors.add(new FieldViolation("heightCm", "OUT_OF_RANGE"));
		}
		if (!errors.isEmpty()) {
			throw new FieldValidationException(errors);
		}
	}

}
