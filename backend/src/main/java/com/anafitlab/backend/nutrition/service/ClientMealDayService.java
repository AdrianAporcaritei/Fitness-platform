package com.anafitlab.backend.nutrition.service;

import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.time.temporal.TemporalAdjusters;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.auth.repository.AppUserRepository;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.error.FieldValidationException;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.nutrition.dto.ClientMealDayResponse;
import com.anafitlab.backend.nutrition.dto.DayTargetResponse;
import com.anafitlab.backend.nutrition.dto.MealDayRangeResponse;
import com.anafitlab.backend.nutrition.dto.MealDaySummaryResponse;
import com.anafitlab.backend.nutrition.entity.MealPlan;
import com.anafitlab.backend.nutrition.entity.MealPlanDay;
import com.anafitlab.backend.nutrition.repository.ClientMealDayQuery;
import com.anafitlab.backend.nutrition.repository.MealPlanDayRepository;
import com.anafitlab.backend.nutrition.repository.NutritionTargetRepository;

/** Read-only calendar view of a client's meal plans: totals over a date range and one day in full. */
@Service
public class ClientMealDayService {

	/** The longest range, inclusive. */
	private static final int MAX_RANGE_DAYS = 62;

	private final ClientMealPlanService plans;

	private final ClientMealDayQuery query;

	private final MealPlanDayRepository days;

	private final MealPlanResponses responses;

	private final AppUserRepository users;

	private final ClientDates dates;

	private final ClientMealEditGuard guard;

	private final NutritionTargetRepository targets;

	ClientMealDayService(ClientMealPlanService plans, ClientMealDayQuery query, MealPlanDayRepository days,
			MealPlanResponses responses, AppUserRepository users, ClientDates dates, ClientMealEditGuard guard,
			NutritionTargetRepository targets) {
		this.plans = plans;
		this.query = query;
		this.days = days;
		this.responses = responses;
		this.users = users;
		this.dates = dates;
		this.guard = guard;
		this.targets = targets;
	}

	/** Both dates null means Monday to Sunday of the client's today; only one of them is a validation error. */
	@Transactional(readOnly = true)
	public MealDayRangeResponse range(CurrentUser caller, UUID clientId, LocalDate from, LocalDate to) {
		List<MealPlan> visible = plans.visiblePlans(caller, clientId);
		LocalDate today = today(clientId);
		if (from == null && to == null) {
			from = today.with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
			to = from.plusDays(6);
		}
		else if (from == null || to == null) {
			throw FieldValidationException.of(from == null ? "from" : "to", "REQUIRED");
		}
		else if (to.isBefore(from) || ChronoUnit.DAYS.between(from, to) >= MAX_RANGE_DAYS) {
			throw FieldValidationException.of("to", "OUT_OF_RANGE");
		}
		Map<UUID, Map<Integer, Nutrients>> totals = query.totals(visible.stream().map(MealPlan::getId).toList());
		List<MealDaySummaryResponse> summaries = new ArrayList<>();
		for (LocalDate date = from; !date.isAfter(to); date = date.plusDays(1)) {
			MealPlan plan = planOn(visible, date);
			if (plan == null) {
				continue;
			}
			int index = (int) ChronoUnit.DAYS.between(plan.getStartDate(), date);
			Nutrients dayTotals = totals.getOrDefault(plan.getId(), Map.of()).get(index);
			if (dayTotals != null) {
				summaries.add(new MealDaySummaryResponse(date, plan.getId(), MealPlanResponses.nutrients(dayTotals)));
			}
		}
		return new MealDayRangeResponse(today, from, to, summaries);
	}

	@Transactional(readOnly = true)
	public ClientMealDayResponse day(CurrentUser caller, UUID clientId, LocalDate date, String language) {
		return findDay(caller, clientId, date, language).orElseThrow(ClientMealDayService::notFound);
	}

	/** The plan day after the read-access check, or empty when no visible plan has a day on that date. */
	@Transactional(readOnly = true)
	public Optional<ClientMealDayResponse> findDay(CurrentUser caller, UUID clientId, LocalDate date,
			String language) {
		List<MealPlan> visible = plans.visiblePlans(caller, clientId);
		MealPlan plan = planOn(visible, date);
		if (plan == null) {
			return Optional.empty();
		}
		int index = (int) ChronoUnit.DAYS.between(plan.getStartDate(), date);
		return days.findByPlanAndIndex(plan.getId(), index).map(day -> {
			LocalDate today = today(clientId);
			return new ClientMealDayResponse(date, today, plan.getId(), plan.getName(), plan.getStatus(), index,
					day.getNotes(), guard.canEdit(caller, plan, date, today),
					responses.meals(day, language, caller.id(), clientId),
					MealPlanResponses.nutrients(MealPlanCalculator.dayTotals(day)),
					targets.findFirstByClientIdAndValidFromLessThanEqualOrderByValidFromDesc(clientId, date)
						.map(DayTargetResponse::from)
						.orElse(null));
		});
	}

	/** The plan covering the date; plans of one client never overlap. */
	private static MealPlan planOn(List<MealPlan> visible, LocalDate date) {
		return visible.stream()
			.filter(p -> !date.isBefore(p.getStartDate()) && !date.isAfter(ClientDates.endDate(p)))
			.findFirst()
			.orElse(null);
	}

	private LocalDate today(UUID clientId) {
		return dates.today(users.findById(clientId).orElseThrow());
	}

	private static ApiException notFound() {
		return new ApiException(HttpStatus.NOT_FOUND, "MEAL_DAY_NOT_FOUND");
	}

}
