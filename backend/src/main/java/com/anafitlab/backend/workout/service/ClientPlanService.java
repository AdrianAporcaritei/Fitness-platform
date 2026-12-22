package com.anafitlab.backend.workout.service;

import java.time.Clock;
import java.time.DayOfWeek;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.client.service.ClientAccessPolicy;
import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.repository.AppUserRepository;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.error.FieldValidationException;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.notification.dto.NotificationPayload;
import com.anafitlab.backend.notification.dto.NotificationType;
import com.anafitlab.backend.notification.service.NotificationService;
import com.anafitlab.backend.workout.dto.AssignWorkoutPlanRequest;
import com.anafitlab.backend.workout.dto.ChangePlanStartRequest;
import com.anafitlab.backend.workout.dto.WorkoutPlanResponse;
import com.anafitlab.backend.workout.entity.Workout;
import com.anafitlab.backend.workout.entity.WorkoutPlan;
import com.anafitlab.backend.workout.entity.WorkoutPlanStatus;
import com.anafitlab.backend.workout.entity.WorkoutStatus;
import com.anafitlab.backend.workout.repository.WorkoutPlanRepository;
import com.anafitlab.backend.workout.repository.WorkoutRepository;

/** Operations on plans assigned to a client (dated deep copies of a template). */
@Service
public class ClientPlanService {

	private final WorkoutPlanService plans;

	private final WorkoutPlanRepository planRepository;

	private final WorkoutRepository workouts;

	private final ClientAccessPolicy access;

	private final Clock clock;

	private final AppUserRepository users;

	private final NotificationService notifications;

	ClientPlanService(WorkoutPlanService plans, WorkoutPlanRepository planRepository, WorkoutRepository workouts,
			ClientAccessPolicy access, Clock clock,
			AppUserRepository users, NotificationService notifications) {
		this.users = users;
		this.notifications = notifications;
		this.plans = plans;
		this.planRepository = planRepository;
		this.workouts = workouts;
		this.access = access;
		this.clock = clock;
	}

	@Transactional
	public WorkoutPlanResponse assign(CurrentUser coach, UUID templateId, AssignWorkoutPlanRequest request) {
		WorkoutPlan template = plans.loadForUpdate(coach, templateId);
		plans.requireTemplate(template);
		access.requireWriteAccess(coach, request.clientId());
		if (request.startDate().getDayOfWeek() != DayOfWeek.MONDAY) {
			throw FieldValidationException.of("startDate", "NOT_MONDAY");
		}

		WorkoutPlan plan = new WorkoutPlan();
		plan.setCoachId(coach.id());
		plan.setName(template.getName());
		plan.setDescription(template.getDescription());
		plan.setWeeks(template.getWeeks());
		plan.setClientId(request.clientId());
		plan.setStartDate(request.startDate());
		plan.setStatus(WorkoutPlanStatus.ACTIVE);
		plan.setSourceTemplateId(template.getId());
		plan = planRepository.saveAndFlush(plan);

		Instant now = clock.instant().truncatedTo(ChronoUnit.MICROS);
		List<Workout> sources = workouts.findByWorkoutPlanIdOrderByDayIndexAscCreatedAtAscIdAsc(template.getId());
		for (int i = 0; i < sources.size(); i++) {
			Workout original = sources.get(i);
			workouts.save(plans.copyInto(original, plan, original.getDayIndex(), now.plus(i, ChronoUnit.MICROS)));
		}
		workouts.flush();
		notifications.notify(coach.id(), request.clientId(), NotificationType.WORKOUT_ASSIGNED,
				NotificationPayload.workoutPlanAssigned(plan.getId(), plan.getName(), plan.getStartDate()));
		return plans.response(plan);
	}

	/** Ends a plan: PLANNED workouts from the client's today on are deleted, the rest is kept. */
	@Transactional
	public WorkoutPlanResponse end(CurrentUser coach, UUID id) {
		WorkoutPlan plan = plans.loadClientPlanForWrite(coach, id);
		AppUser client = users.findById(plan.getClientId()).orElseThrow();
		LocalDate today = clock.instant().atZone(ZoneId.of(client.getTimezone())).toLocalDate();
		// Save the plan first: the bulk query below clears the persistence context and detaches it.
		plan.setStatus(WorkoutPlanStatus.ENDED);
		plan.setEndedAt(clock.instant().truncatedTo(ChronoUnit.MICROS));
		plan.touch();
		planRepository.saveAndFlush(plan);
		workouts.deletePlannedFrom(plan.getId(), today);
		return plans.response(plan);
	}

	/** Moves the whole plan to a new Monday; only possible while every workout is still PLANNED. */
	@Transactional
	public WorkoutPlanResponse changeStart(CurrentUser coach, UUID id, ChangePlanStartRequest request) {
		WorkoutPlan plan = plans.loadClientPlanForWrite(coach, id);
		workouts.lockByWorkoutPlanId(plan.getId());
		if (workouts.existsByWorkoutPlanIdAndStatusNot(plan.getId(), WorkoutStatus.PLANNED)) {
			throw new ApiException(HttpStatus.CONFLICT, "PLAN_HAS_HISTORY");
		}
		if (request.startDate().getDayOfWeek() != DayOfWeek.MONDAY) {
			throw FieldValidationException.of("startDate", "NOT_MONDAY");
		}
		plan.setStartDate(request.startDate());
		plan.touch();
		planRepository.saveAndFlush(plan);
		workouts.restartDates(plan.getId(), request.startDate());
		return plans.response(plan);
	}

}
