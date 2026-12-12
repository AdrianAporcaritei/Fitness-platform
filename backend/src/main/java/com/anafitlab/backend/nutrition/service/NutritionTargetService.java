package com.anafitlab.backend.nutrition.service;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Clock;
import java.time.LocalDate;
import java.time.Period;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.client.entity.CoachClient;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.client.repository.CoachClientRepository;
import com.anafitlab.backend.client.service.ClientAccessPolicy;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.nutrition.dto.DayTargetResponse;
import com.anafitlab.backend.nutrition.dto.NutritionCalculationRequest;
import com.anafitlab.backend.nutrition.dto.NutritionCalculationResponse;
import com.anafitlab.backend.nutrition.dto.NutritionTargetRequest;
import com.anafitlab.backend.nutrition.dto.NutritionTargetResponse;
import com.anafitlab.backend.nutrition.entity.NutritionTarget;
import com.anafitlab.backend.nutrition.entity.TargetOrigin;
import com.anafitlab.backend.nutrition.repository.CalculationRows;
import com.anafitlab.backend.nutrition.repository.NutritionTargetRepository;
import com.anafitlab.backend.profile.dto.AuthorResponse;
import com.anafitlab.backend.profile.entity.BmrFormula;
import com.anafitlab.backend.profile.entity.ClientProfile;
import com.anafitlab.backend.profile.entity.GoalStatus;
import com.anafitlab.backend.profile.entity.ProgressMeasurement;
import com.anafitlab.backend.profile.repository.ClientProfileRepository;
import com.anafitlab.backend.profile.repository.GoalRepository;
import com.anafitlab.backend.profile.repository.ProgressMeasurementRepository;
import com.anafitlab.backend.profile.service.AuthorLookup;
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
	private final CoachClientRepository links;
	private final NutritionTargetRepository targets;
	private final CalculationRows calculations;
	private final AuthorLookup authors;
	private final Clock clock;

	NutritionTargetService(ClientAccessPolicy policy, ClientProfileRepository profiles,
			ProgressMeasurementRepository measurements, GoalRepository goals, ClientToday clientToday,
			CoachClientRepository links, NutritionTargetRepository targets, CalculationRows calculations,
			AuthorLookup authors, Clock clock) {
		this.policy = policy;
		this.profiles = profiles;
		this.measurements = measurements;
		this.goals = goals;
		this.clientToday = clientToday;
		this.links = links;
		this.targets = targets;
		this.calculations = calculations;
		this.authors = authors;
		this.clock = clock;
	}

	/** All of the client's targets, whoever set them, newest {@code validFrom} first. */
	@Transactional(readOnly = true)
	public List<NutritionTargetResponse> list(CurrentUser caller, UUID clientId) {
		policy.requireReadAccess(caller, clientId);
		List<NutritionTarget> found = targets.findByClientIdOrderByValidFromDesc(clientId);
		Map<UUID, AuthorResponse> setBy = authors.byIds(found.stream().map(NutritionTarget::getSetBy).toList());
		Map<UUID, NutritionCalculationResponse> calculated = calculations
			.byTargetIds(found.stream().map(NutritionTarget::getId).toList());
		return found.stream()
			.map(t -> NutritionTargetResponse.from(t, setBy.get(t.getSetBy()), calculated.get(t.getId())))
			.toList();
	}

	/**
	 * The target in force on each day of {@code from..to} (the newest one starting on or before the day), in one read.
	 * No access check: the caller checks. Days before the client's first target are absent.
	 */
	@Transactional(readOnly = true)
	public Map<LocalDate, DayTargetResponse> targetsByDay(UUID clientId, LocalDate from, LocalDate to) {
		List<NutritionTarget> newestFirst = targets.findByClientIdOrderByValidFromDesc(clientId);
		Map<LocalDate, DayTargetResponse> byDay = new LinkedHashMap<>();
		for (LocalDate day = from; !day.isAfter(to); day = day.plusDays(1)) {
			LocalDate d = day;
			newestFirst.stream()
				.filter(t -> !t.getValidFrom().isAfter(d))
				.findFirst()
				.ifPresent(t -> byDay.put(d, DayTargetResponse.from(t)));
		}
		return byDay;
	}

	/**
	 * Saves a target from the client's today. Serialized on the coach-client link row: every target that starts today
	 * or later (the client's today can move back with their timezone) is replaced, and the newest earlier one is
	 * closed the day before. The origin is CALCULATED only when all four numbers equal the recalculation.
	 */
	@Transactional
	public NutritionTargetResponse create(CurrentUser caller, UUID clientId, NutritionTargetRequest request) {
		// Lock first, so the status check reads the row as locked, not an instance loaded before the lock.
		Optional<CoachClient> link = links.findCurrentByClientIdForUpdate(clientId);
		if (caller.role() != Role.COACH) {
			throw new AccessDeniedException("Only coaches set nutrition targets");
		}
		link.filter(l -> l.getStatus() == RelationshipStatus.ACTIVE && l.getCoachId().equals(caller.id()))
			.orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "CLIENT_NOT_FOUND"));
		LocalDate today = clientToday.of(clientId);

		TargetInputs inputs = null;
		CalculationResult result = null;
		if (request.calculation() != null) {
			inputs = inputs(clientId, today, request.calculation());
			result = NutritionCalculator.calculate(inputs.input());
		}
		TargetOrigin origin = result != null && matches(request, result) ? TargetOrigin.CALCULATED
				: TargetOrigin.MANUAL_OVERRIDE;

		// Today can move back with the client's timezone, so more than one target may start on or after it.
		targets.deleteStartingOnOrAfter(clientId, today);
		targets.findFirstByClientIdAndValidFromLessThanEqualOrderByValidFromDesc(clientId, today)
			.filter(previous -> previous.getValidTo() == null || !previous.getValidTo().isBefore(today))
			.ifPresent(previous -> previous.setValidTo(today.minusDays(1)));
		targets.flush();

		NutritionTarget target = new NutritionTarget();
		target.setClientId(clientId);
		target.setValidFrom(today);
		target.setKcal(request.kcal());
		target.setProteinG(grams(request.proteinG()));
		target.setCarbsG(grams(request.carbsG()));
		target.setFatG(grams(request.fatG()));
		target.setOrigin(origin);
		target.setSetBy(caller.id());
		target.setCreatedAt(clock.instant());
		target = targets.saveAndFlush(target);

		NutritionCalculationResponse calculation = null;
		if (result != null) {
			BmrFormula formula = inputs.input().formula();
			calculations.insert(target.getId(), formula, inputs, result, target.getCreatedAt());
			calculation = NutritionCalculationResponse.from(formula, inputs, result);
		}
		AuthorResponse setBy = authors.byIds(List.of(caller.id())).get(caller.id());
		return NutritionTargetResponse.from(target, setBy, calculation);
	}

	private static boolean matches(NutritionTargetRequest request, CalculationResult result) {
		return request.kcal() == result.kcal() && equal(request.proteinG(), result.proteinG())
				&& equal(request.carbsG(), result.carbsG()) && equal(request.fatG(), result.fatG());
	}

	/** The stored scale, so the create response and the list show the same numbers. */
	private static BigDecimal grams(BigDecimal value) {
		return value.setScale(1, RoundingMode.HALF_UP);
	}

	private static boolean equal(BigDecimal sent, int calculated) {
		return sent.compareTo(BigDecimal.valueOf(calculated)) == 0;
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
