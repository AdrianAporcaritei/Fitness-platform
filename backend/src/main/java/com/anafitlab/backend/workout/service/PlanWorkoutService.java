package com.anafitlab.backend.workout.service;

import java.time.Clock;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.error.FieldValidationException;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.workout.dto.AddPlanWorkoutRequest;
import com.anafitlab.backend.workout.dto.MovePlanWorkoutRequest;
import com.anafitlab.backend.workout.dto.PlanWorkoutResponse;
import com.anafitlab.backend.workout.dto.WorkoutPlanResponse;
import com.anafitlab.backend.workout.dto.WorkoutRequest;
import com.anafitlab.backend.workout.dto.WorkoutResponse;
import com.anafitlab.backend.workout.entity.Exercise;
import com.anafitlab.backend.workout.entity.Workout;
import com.anafitlab.backend.workout.entity.WorkoutPlan;
import com.anafitlab.backend.workout.entity.WorkoutStatus;
import com.anafitlab.backend.workout.repository.WorkoutPlanRepository;
import com.anafitlab.backend.workout.repository.WorkoutRepository;
import com.anafitlab.backend.workout.util.PlanDays;

/** Workouts inside a plan: copies of library workouts that the coach can edit, move and remove. */
@Service
public class PlanWorkoutService {

	private final WorkoutPlanService plans;

	private final WorkoutPlanRepository planRepository;

	private final WorkoutRepository workouts;

	private final WorkoutContent content;

	private final WorkoutContentValidator validator;

	private final Clock clock;

	PlanWorkoutService(WorkoutPlanService plans, WorkoutPlanRepository planRepository, WorkoutRepository workouts, WorkoutContent content,
			WorkoutContentValidator validator, Clock clock) {
		this.plans = plans;
		this.planRepository = planRepository;
		this.workouts = workouts;
		this.content = content;
		this.validator = validator;
		this.clock = clock;
	}

	@Transactional
	public WorkoutPlanResponse add(CurrentUser coach, UUID planId, AddPlanWorkoutRequest request) {
		WorkoutPlan plan = plans.loadForUpdate(coach, planId);
		Workout source = workouts.findLibrary(request.libraryWorkoutId(), coach.id())
			.orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "WORKOUT_NOT_FOUND"));
		int dayIndex = request.dayIndex();
		checkDay(plan, dayIndex);
		workouts.saveAndFlush(plans.copyInto(source, plan, dayIndex, now()));
		plan.touch();
		return plans.response(planRepository.saveAndFlush(plan));
	}

	@Transactional(readOnly = true)
	public PlanWorkoutResponse get(CurrentUser coach, UUID planId, UUID workoutId) {
		WorkoutPlan plan = planRepository.findByIdAndCoachId(planId, coach.id())
			.orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "WORKOUT_PLAN_NOT_FOUND"));
		Workout workout = workouts.findByIdAndWorkoutPlanId(workoutId, planId).orElseThrow(PlanWorkoutService::notFound);
		return toResponse(plan, workout, content.visibleById(coach, WorkoutContent.exerciseIds(workout)));
	}

	@Transactional
	public PlanWorkoutResponse update(CurrentUser coach, UUID planId, UUID workoutId, WorkoutRequest request) {
		validator.checkExerciseCount(request);
		WorkoutPlan plan = plans.loadForUpdate(coach, planId);
		Workout workout = workouts.findForUpdateByIdAndWorkoutPlanId(workoutId, planId)
			.orElseThrow(PlanWorkoutService::notFound);
		requireEditable(workout);
		Set<UUID> existing = WorkoutContent.exerciseIds(workout);
		Set<UUID> lookup = WorkoutContent.requestedIds(request);
		lookup.addAll(existing);
		Map<UUID, Exercise> visible = content.visibleById(coach, lookup);
		validator.validate(request, WorkoutContent.allowed(visible, existing));
		workout.getExercises().clear();
		workouts.flush();
		WorkoutContent.apply(workout, request);
		workout.touch();
		Workout saved = workouts.saveAndFlush(workout);
		plan.touch();
		planRepository.saveAndFlush(plan);
		return toResponse(plan, saved, visible);
	}

	@Transactional
	public WorkoutPlanResponse move(CurrentUser coach, UUID planId, UUID workoutId, MovePlanWorkoutRequest request) {
		WorkoutPlan plan = plans.loadForUpdate(coach, planId);
		Workout workout = workouts.findForUpdateByIdAndWorkoutPlanId(workoutId, planId)
			.orElseThrow(PlanWorkoutService::notFound);
		int dayIndex = request.dayIndex();
		if (dayIndex != workout.getDayIndex()) {
			checkDay(plan, dayIndex);
			requireEditable(workout);
			workout.setDayIndex(dayIndex);
			workout.setCreatedAt(now());
			workouts.saveAndFlush(workout);
		}
		else if (!PlanDays.inRange(dayIndex, plan.getWeeks())) {
			throw outOfRange();
		}
		plan.touch();
		return plans.response(planRepository.saveAndFlush(plan));
	}

	@Transactional
	public WorkoutPlanResponse remove(CurrentUser coach, UUID planId, UUID workoutId) {
		WorkoutPlan plan = plans.loadForUpdate(coach, planId);
		Workout workout = workouts.findForUpdateByIdAndWorkoutPlanId(workoutId, planId)
			.orElseThrow(PlanWorkoutService::notFound);
		requireEditable(workout);
		workouts.delete(workout);
		workouts.flush();
		plan.touch();
		return plans.response(planRepository.saveAndFlush(plan));
	}

	/** Range first, then capacity of the target day. */
	private void checkDay(WorkoutPlan plan, int dayIndex) {
		if (!PlanDays.inRange(dayIndex, plan.getWeeks())) {
			throw outOfRange();
		}
		if (workouts.countByWorkoutPlanIdAndDayIndex(plan.getId(), dayIndex) >= PlanDays.MAX_PER_DAY) {
			throw new ApiException(HttpStatus.CONFLICT, "PLAN_DAY_FULL");
		}
	}

	private static void requireEditable(Workout workout) {
		if (workout.getStatus() == WorkoutStatus.COMPLETED) {
			throw new ApiException(HttpStatus.CONFLICT, "WORKOUT_COMPLETED");
		}
	}

	private PlanWorkoutResponse toResponse(WorkoutPlan plan, Workout workout, Map<UUID, Exercise> visible) {
		WorkoutResponse base = WorkoutContent.toResponse(workout, visible);
		return new PlanWorkoutResponse(base.id(), base.name(), base.description(), base.exercises(),
				base.createdAt(), base.updatedAt(), plan.getId(), plan.getName(), workout.getDayIndex());
	}

	private Instant now() {
		return clock.instant().truncatedTo(ChronoUnit.MICROS);
	}

	private static FieldValidationException outOfRange() {
		return FieldValidationException.of("dayIndex", "OUT_OF_RANGE");
	}

	private static ApiException notFound() {
		return new ApiException(HttpStatus.NOT_FOUND, "WORKOUT_NOT_FOUND");
	}

}
