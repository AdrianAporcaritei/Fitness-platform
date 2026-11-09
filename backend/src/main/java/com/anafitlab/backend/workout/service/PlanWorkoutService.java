package com.anafitlab.backend.workout.service;

import java.time.Clock;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.Map;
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
import com.anafitlab.backend.profile.service.ClientToday;
import com.anafitlab.backend.workout.repository.FeedbackRepository;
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

	private final FeedbackRepository feedback;

	private final ClientToday clientToday;

	PlanWorkoutService(WorkoutPlanService plans, WorkoutPlanRepository planRepository, WorkoutRepository workouts, WorkoutContent content,
			WorkoutContentValidator validator, Clock clock, FeedbackRepository feedback, ClientToday clientToday) {
		this.plans = plans;
		this.planRepository = planRepository;
		this.workouts = workouts;
		this.content = content;
		this.validator = validator;
		this.clock = clock;
		this.feedback = feedback;
		this.clientToday = clientToday;
	}

	@Transactional
	public WorkoutPlanResponse add(CurrentUser coach, UUID planId, AddPlanWorkoutRequest request) {
		WorkoutPlan plan = plans.loadForWrite(coach, planId);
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
		WorkoutPlan plan = plans.loadForRead(coach, planId);
		Workout workout = workouts.findByIdAndWorkoutPlanId(workoutId, planId).orElseThrow(PlanWorkoutService::notFound);
		return toResponse(plan, workout, content.visibleById(coach, WorkoutContent.exerciseIds(workout)));
	}

	@Transactional
	public PlanWorkoutResponse update(CurrentUser coach, UUID planId, UUID workoutId, WorkoutRequest request) {
		validator.checkExerciseCount(request);
		WorkoutPlan plan = plans.loadForWrite(coach, planId);
		Workout workout = workouts.findForUpdateByIdAndWorkoutPlanId(workoutId, planId)
			.orElseThrow(PlanWorkoutService::notFound);
		requirePlanned(workout);
		Map<UUID, Exercise> visible = content.replaceContent(coach, workout, request, validator, workouts);
		workout.touch();
		Workout saved = workouts.saveAndFlush(workout);
		plan.touch();
		planRepository.saveAndFlush(plan);
		return toResponse(plan, saved, visible);
	}

	@Transactional
	public WorkoutPlanResponse move(CurrentUser coach, UUID planId, UUID workoutId, MovePlanWorkoutRequest request) {
		WorkoutPlan plan = plans.loadForWrite(coach, planId);
		Workout workout = workouts.findForUpdateByIdAndWorkoutPlanId(workoutId, planId)
			.orElseThrow(PlanWorkoutService::notFound);
		int dayIndex = request.dayIndex();
		if (dayIndex != workout.getDayIndex()) {
			checkDay(plan, dayIndex);
			requirePlanned(workout);
			workout.setDayIndex(dayIndex);
			if (!plan.isTemplate()) {
				workout.setScheduledDate(PlanDays.dateOf(plan.getStartDate(), dayIndex));
			}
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
		WorkoutPlan plan = plans.loadForWrite(coach, planId);
		Workout workout = workouts.findForUpdateByIdAndWorkoutPlanId(workoutId, planId)
			.orElseThrow(PlanWorkoutService::notFound);
		requirePlanned(workout);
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

	/** Only a PLANNED plan workout can be changed, moved or removed (templates and client plans alike). */
	static void requirePlanned(Workout workout) {
		if (workout.getStatus() != WorkoutStatus.PLANNED) {
			throw new ApiException(HttpStatus.CONFLICT, "WORKOUT_NOT_PLANNED");
		}
	}

	private PlanWorkoutResponse toResponse(WorkoutPlan plan, Workout workout, Map<UUID, Exercise> visible) {
		WorkoutResponse base = WorkoutContent.toResponse(workout, visible);
		UUID clientId = workout.getClientId();
		boolean missed = clientId != null
				&& WorkoutTransitions.missed(workout.getStatus(), workout.getScheduledDate(), clientToday.of(clientId));
		Integer rating = clientId == null ? null
				: feedback.findByWorkoutId(workout.getId()).map(f -> (int) f.getRating()).orElse(null);
		return new PlanWorkoutResponse(base.id(), base.name(), base.description(), base.exercises(),
				base.createdAt(), base.updatedAt(), plan.getId(), plan.getName(), workout.getDayIndex(),
				workout.getStartedAt(), workout.getCompletedAt(), workout.getClientNotes(),
				workout.getPerceivedExertion(), rating, missed, workout.getStatus());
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
