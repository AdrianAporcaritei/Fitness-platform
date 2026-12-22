package com.anafitlab.backend.nutrition.service;

import java.time.Clock;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.repository.AppUserRepository;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.client.repository.CoachClientRepository;
import com.anafitlab.backend.client.service.ClientAccessPolicy;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.error.FieldValidationException;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.notification.dto.NotificationPayload;
import com.anafitlab.backend.notification.dto.NotificationType;
import com.anafitlab.backend.notification.service.NotificationService;
import com.anafitlab.backend.nutrition.dto.AssignMealPlanRequest;
import com.anafitlab.backend.nutrition.dto.ClientMealPlanResponse;
import com.anafitlab.backend.nutrition.entity.MealPlan;
import com.anafitlab.backend.nutrition.entity.MealPlanDay;
import com.anafitlab.backend.nutrition.entity.MealPlanStatus;
import com.anafitlab.backend.nutrition.repository.MealPlanRepository;

/** Meal plans assigned to a client: dated deep copies of a coach's template. */
@Service
public class ClientMealPlanService {

	private final MealPlanService templates;

	private final MealPlanRepository plans;

	private final CoachClientRepository links;

	private final AppUserRepository users;

	private final ClientAccessPolicy access;

	private final ClientDates dates;

	private final NotificationService notifications;

	private final Clock clock;

	ClientMealPlanService(MealPlanService templates, MealPlanRepository plans, CoachClientRepository links,
			AppUserRepository users, ClientAccessPolicy access, ClientDates dates,
			NotificationService notifications, Clock clock) {
		this.templates = templates;
		this.plans = plans;
		this.links = links;
		this.users = users;
		this.access = access;
		this.dates = dates;
		this.notifications = notifications;
		this.clock = clock;
	}

	/**
	 * Copies the template onto the client's calendar; the template's cycle repeats over the plan's days. The lock on
	 * the coach-client row makes concurrent assigns for the same client run one after the other, so the overlap check
	 * sees every committed plan.
	 */
	@Transactional
	public ClientMealPlanResponse assign(CurrentUser coach, UUID templateId, AssignMealPlanRequest request) {
		MealPlan template = templates.loadOwnForUpdate(coach, templateId);
		UUID clientId = request.clientId();
		links.findCurrentByCoachIdAndClientIdForUpdate(coach.id(), clientId)
			.filter(link -> link.getStatus() == RelationshipStatus.ACTIVE)
			.orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "CLIENT_NOT_FOUND"));
		AppUser client = users.findById(clientId).orElseThrow();
		LocalDate start = request.startDate();
		if (start.isBefore(dates.today(client))) {
			throw FieldValidationException.of("startDate", "IN_PAST");
		}
		LocalDate end = start.plusDays(request.lengthDays() - 1L);
		for (MealPlan existing : plans.findByClientIdOrderByStartDateDesc(clientId)) {
			if (!start.isAfter(ClientDates.endDate(existing)) && !existing.getStartDate().isAfter(end)) {
				throw new ApiException(HttpStatus.CONFLICT, "MEAL_PLAN_OVERLAP");
			}
		}

		MealPlan plan = new MealPlan();
		plan.setCoachId(coach.id());
		plan.setClientId(clientId);
		plan.setSourceTemplateId(template.getId());
		plan.setName(template.getName());
		plan.setDescription(template.getDescription());
		plan.setCycleDays(template.getCycleDays());
		plan.setStartDate(start);
		plan.setLengthDays(request.lengthDays());
		plan.setStatus(MealPlanStatus.ACTIVE);
		// Template days are ordered by their contiguous index 0 .. cycleDays - 1.
		List<MealPlanDay> cycle = template.getDays();
		for (int d = 0; d < request.lengthDays(); d++) {
			MealPlanDay day = MealPlanDays.copyDay(cycle.get(d % cycle.size()), d);
			MealPlanDays.markPlanned(day);
			day.setMealPlan(plan);
			plan.getDays().add(day);
		}
		MealPlan saved = plans.saveAndFlush(plan);
		notifications.notify(coach.id(), clientId, NotificationType.MEAL_PLAN_ASSIGNED,
				NotificationPayload.mealPlanAssigned(saved.getId(), saved.getName(), saved.getStartDate()));
		return ClientMealPlanResponse.of(saved);
	}

	@Transactional(readOnly = true)
	public List<ClientMealPlanResponse> list(CurrentUser caller, UUID clientId) {
		return visiblePlans(caller, clientId).stream().map(ClientMealPlanResponse::of).toList();
	}

	/**
	 * The client's plans the caller may see, newest start first, after the read-access check (404 CLIENT_NOT_FOUND):
	 * a coach sees only the plans they assigned, the client sees all of theirs.
	 */
	@Transactional(readOnly = true)
	public List<MealPlan> visiblePlans(CurrentUser caller, UUID clientId) {
		access.requireReadAccess(caller, clientId);
		List<MealPlan> all = plans.findByClientIdOrderByStartDateDesc(clientId);
		if (caller.role() == Role.COACH) {
			return all.stream().filter(p -> p.getCoachId().equals(caller.id())).toList();
		}
		return all;
	}

	/**
	 * Ends a plan today (the client's date): the days after today are removed and the plan keeps its started days.
	 */
	@Transactional
	public ClientMealPlanResponse end(CurrentUser coach, UUID clientId, UUID planId) {
		MealPlan plan = loadOwnForUpdate(coach, clientId, planId);
		if (plan.getStatus() == MealPlanStatus.ENDED) {
			throw new ApiException(HttpStatus.CONFLICT, "PLAN_ENDED");
		}
		LocalDate today = dates.today(users.findById(clientId).orElseThrow());
		if (plan.getStartDate().isAfter(today)) {
			throw new ApiException(HttpStatus.CONFLICT, "PLAN_NOT_STARTED");
		}
		// A plan that already ran its course keeps its length: ending never lengthens it.
		int lastIndex = (int) Math.min(ChronoUnit.DAYS.between(plan.getStartDate(), today), plan.getLengthDays() - 1L);
		plan.getDays().removeIf(day -> day.getDayIndex() > lastIndex);
		plan.setLengthDays(lastIndex + 1);
		plan.setStatus(MealPlanStatus.ENDED);
		plan.setEndedAt(clock.instant());
		return ClientMealPlanResponse.of(plans.saveAndFlush(plan));
	}

	/** Deletes a plan that has not started yet, with its days. */
	@Transactional
	public void delete(CurrentUser coach, UUID clientId, UUID planId) {
		MealPlan plan = loadOwnForUpdate(coach, clientId, planId);
		if (!plan.getStartDate().isAfter(dates.today(users.findById(clientId).orElseThrow()))) {
			throw new ApiException(HttpStatus.CONFLICT, "PLAN_STARTED");
		}
		plans.delete(plan);
		plans.flush();
	}

	private MealPlan loadOwnForUpdate(CurrentUser coach, UUID clientId, UUID planId) {
		access.requireWriteAccess(coach, clientId);
		return plans.findForUpdateByIdAndClientIdAndCoachId(planId, clientId, coach.id())
			.orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "MEAL_PLAN_NOT_FOUND"));
	}

}
