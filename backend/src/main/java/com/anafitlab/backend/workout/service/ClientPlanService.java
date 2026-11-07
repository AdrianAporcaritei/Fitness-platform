package com.anafitlab.backend.workout.service;

import java.time.Clock;
import java.time.DayOfWeek;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.UUID;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.client.service.ClientAccessPolicy;
import com.anafitlab.backend.common.error.FieldValidationException;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.workout.dto.AssignWorkoutPlanRequest;
import com.anafitlab.backend.workout.dto.WorkoutPlanResponse;
import com.anafitlab.backend.workout.entity.Workout;
import com.anafitlab.backend.workout.entity.WorkoutPlan;
import com.anafitlab.backend.workout.entity.WorkoutPlanStatus;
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

	ClientPlanService(WorkoutPlanService plans, WorkoutPlanRepository planRepository, WorkoutRepository workouts,
			ClientAccessPolicy access, Clock clock) {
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
		return plans.response(plan);
	}

}
