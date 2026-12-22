package com.anafitlab.backend.workout.service;

import java.time.Clock;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.repository.AppUserRepository;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.client.service.ClientAccessPolicy;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.error.FieldValidationException;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.notification.dto.NotificationPayload;
import com.anafitlab.backend.notification.dto.NotificationType;
import com.anafitlab.backend.notification.service.NotificationService;
import com.anafitlab.backend.workout.dto.BookWorkoutRequest;
import com.anafitlab.backend.workout.dto.ScheduledWorkoutRequest;
import com.anafitlab.backend.workout.dto.ScheduledWorkoutResponse;
import com.anafitlab.backend.workout.dto.WorkoutRequest;
import com.anafitlab.backend.workout.dto.WorkoutResponse;
import com.anafitlab.backend.workout.entity.Exercise;
import com.anafitlab.backend.workout.entity.Workout;
import com.anafitlab.backend.workout.entity.WorkoutPlan;
import com.anafitlab.backend.profile.service.ClientToday;
import com.anafitlab.backend.workout.repository.FeedbackRepository;
import com.anafitlab.backend.workout.repository.WorkoutPlanRepository;
import com.anafitlab.backend.workout.repository.WorkoutRepository;
import com.anafitlab.backend.workout.repository.WorkoutRepository.DatedWorkoutRef;
import com.anafitlab.backend.workout.util.BookingTimes;
import com.anafitlab.backend.workout.util.BookingTimes.BookingTime;
import com.anafitlab.backend.workout.util.PlanDays;

/**
 * Workouts booked for a client on a day: a deep copy of a library workout that the coach can edit, move and delete.
 * The same endpoints also reach the dated workouts of a client plan, which keep the plan's rules (range, day cap,
 * only PLANNED changes, ended plan read-only).
 */
@Service
public class ScheduledWorkoutService {

	private final WorkoutRepository workouts;

	private final WorkoutContent content;

	private final WorkoutContentValidator validator;

	private final ClientAccessPolicy policy;

	private final AppUserRepository users;

	private final WorkoutPlanService plans;

	private final WorkoutPlanRepository planRepository;

	private final Clock clock;

	private final FeedbackRepository feedback;

	private final ClientToday clientToday;

	private final NotificationService notifications;

	ScheduledWorkoutService(WorkoutRepository workouts, WorkoutContent content, WorkoutContentValidator validator,
			ClientAccessPolicy policy, AppUserRepository users, WorkoutPlanService plans,
			WorkoutPlanRepository planRepository, Clock clock, FeedbackRepository feedback, ClientToday clientToday,
			NotificationService notifications) {
		this.workouts = workouts;
		this.content = content;
		this.validator = validator;
		this.policy = policy;
		this.users = users;
		this.plans = plans;
		this.planRepository = planRepository;
		this.clock = clock;
		this.feedback = feedback;
		this.clientToday = clientToday;
		this.notifications = notifications;
	}

	@Transactional
	public ScheduledWorkoutResponse book(CurrentUser coach, BookWorkoutRequest request) {
		Optional<BookingTime> time = BookingTimes.parse(request.startTime(), request.durationMinutes());
		policy.requireWriteAccess(coach, request.clientId());
		Workout source = workouts.findLibrary(request.workoutId(), coach.id())
			.orElseThrow(ScheduledWorkoutService::notFound);
		Workout copy = new Workout();
		copy.setCoachId(coach.id());
		copy.setClientId(request.clientId());
		copy.setScheduledDate(request.date());
		applyTime(copy, time);
		copy.setName(source.getName());
		copy.setDescription(source.getDescription());
		WorkoutContent.copyContent(source, copy);
		Workout saved = workouts.saveAndFlush(copy);
		notifications.notify(coach.id(), request.clientId(), NotificationType.WORKOUT_ASSIGNED,
				NotificationPayload.workoutBooked(saved.getId(), saved.getName(), saved.getScheduledDate()));
		return toResponse(saved, RelationshipStatus.ACTIVE,
				content.visibleById(coach, WorkoutContent.exerciseIds(saved)));
	}

	@Transactional(readOnly = true)
	public ScheduledWorkoutResponse get(CurrentUser coach, UUID id) {
		Workout workout = workouts.findByIdAndCoachIdAndClientIdIsNotNull(id, coach.id())
			.orElseThrow(ScheduledWorkoutService::notFound);
		RelationshipStatus relationship = policy.relationshipStatus(coach, workout.getClientId())
			.orElseThrow(ScheduledWorkoutService::notFound);
		return toResponse(workout, relationship, content.visibleById(coach, WorkoutContent.exerciseIds(workout)));
	}

	@Transactional
	public ScheduledWorkoutResponse update(CurrentUser coach, UUID id, ScheduledWorkoutRequest request) {
		Optional<BookingTime> time = BookingTimes.parse(request.startTime(), request.durationMinutes());
		WorkoutRequest contentRequest = request.content();
		validator.checkExerciseCount(contentRequest);
		Optional<DatedWorkoutRef> ref = workouts.findRefByIdAndCoachIdAndClientIdIsNotNull(id, coach.id());
		if (ref.isPresent() && ref.get().getWorkoutPlanId() != null) {
			return updatePlanWorkout(coach, id, ref.get(), request, time);
		}
		Workout workout = loadEditable(coach, id);
		Map<UUID, Exercise> visible = content.replaceContent(coach, workout, contentRequest, validator, workouts);
		workout.setScheduledDate(request.scheduledDate());
		applyTime(workout, time);
		workout.touch();
		return toResponse(workouts.saveAndFlush(workout), RelationshipStatus.ACTIVE, visible);
	}

	@Transactional
	public void delete(CurrentUser coach, UUID id) {
		Optional<DatedWorkoutRef> ref = workouts.findRefByIdAndCoachIdAndClientIdIsNotNull(id, coach.id());
		if (ref.isPresent() && ref.get().getWorkoutPlanId() != null) {
			WorkoutPlan plan = lockPlan(coach, ref.get());
			workouts.delete(loadPlanned(coach, id));
			workouts.flush();
			plan.touch();
			planRepository.saveAndFlush(plan);
			return;
		}
		workouts.delete(loadEditable(coach, id));
	}

	/**
	 * A client-plan workout through the booking endpoint: a new date must stay inside the plan and land on a day
	 * with room; it then becomes the last workout of that day. Content and time follow the booking rules.
	 */
	private ScheduledWorkoutResponse updatePlanWorkout(CurrentUser coach, UUID id, DatedWorkoutRef ref,
			ScheduledWorkoutRequest request, Optional<BookingTime> time) {
		WorkoutPlan plan = lockPlan(coach, ref);
		Workout workout = loadPlanned(coach, id);
		LocalDate date = request.scheduledDate();
		if (!date.equals(workout.getScheduledDate())) {
			if (date.isBefore(plan.getStartDate()) || date.isAfter(plan.endDate())) {
				throw FieldValidationException.of("scheduledDate", "OUT_OF_RANGE");
			}
			int dayIndex = (int) PlanDays.dayIndexOf(plan.getStartDate(), date);
			if (workouts.countByWorkoutPlanIdAndDayIndex(plan.getId(), dayIndex) >= PlanDays.MAX_PER_DAY) {
				throw new ApiException(HttpStatus.CONFLICT, "PLAN_DAY_FULL");
			}
			workout.setScheduledDate(date);
			workout.setDayIndex(dayIndex);
			workout.setCreatedAt(clock.instant().truncatedTo(ChronoUnit.MICROS));
		}
		Map<UUID, Exercise> visible = content.replaceContent(coach, workout, request.content(), validator, workouts);
		applyTime(workout, time);
		workout.touch();
		Workout saved = workouts.saveAndFlush(workout);
		plan.touch();
		planRepository.saveAndFlush(plan);
		return toResponse(saved, RelationshipStatus.ACTIVE, visible);
	}

	/**
	 * Locks the workout's plan before the workout (the lock order of every plan write). The client is checked
	 * first so that a client the coach cannot write answers this endpoint's own 404; an ended plan is a 409.
	 */
	private WorkoutPlan lockPlan(CurrentUser coach, DatedWorkoutRef ref) {
		if (!policy.canWrite(coach, ref.getClientId())) {
			throw notFound();
		}
		return plans.loadForWrite(coach, ref.getWorkoutPlanId());
	}

	/** Locks a client-plan workout (its plan already locked); only a PLANNED one can change. */
	private Workout loadPlanned(CurrentUser coach, UUID id) {
		Workout workout = workouts.findForUpdateByIdAndCoachIdAndClientIdIsNotNull(id, coach.id())
			.orElseThrow(ScheduledWorkoutService::notFound);
		PlanWorkoutService.requirePlanned(workout);
		return workout;
	}

	/** Locks the booking, then checks write access (ACTIVE client), then that it is still PLANNED. */
	private Workout loadEditable(CurrentUser coach, UUID id) {
		Workout workout = workouts.findForUpdateByIdAndCoachIdAndClientIdIsNotNull(id, coach.id())
			.orElseThrow(ScheduledWorkoutService::notFound);
		if (!policy.canWrite(coach, workout.getClientId())) {
			throw notFound();
		}
		PlanWorkoutService.requirePlanned(workout);
		return workout;
	}

	private ScheduledWorkoutResponse toResponse(Workout workout, RelationshipStatus relationship,
			Map<UUID, Exercise> details) {
		WorkoutResponse base = WorkoutContent.toResponse(workout, details);
		AppUser client = users.findById(workout.getClientId()).orElseThrow(ScheduledWorkoutService::notFound);
		String planName = workout.getWorkoutPlanId() == null ? null
				: planRepository.findById(workout.getWorkoutPlanId()).map(WorkoutPlan::getName).orElse(null);
		return new ScheduledWorkoutResponse(base.id(), base.name(), base.description(), base.exercises(),
				base.createdAt(), base.updatedAt(), workout.getClientId(), client.getFirstName(),
				client.getLastName(), workout.getScheduledDate(), workout.getStatus(), relationship,
				BookingTimes.format(workout.getStartTime()), workout.getDurationMinutes(), client.getTimezone(),
				workout.getWorkoutPlanId(), planName, workout.getDayIndex(), workout.getStartedAt(),
				workout.getCompletedAt(), workout.getClientNotes(), workout.getPerceivedExertion(),
				feedback.findByWorkoutId(workout.getId()).map(f -> (int) f.getRating()).orElse(null),
				WorkoutTransitions.missed(workout.getStatus(), workout.getScheduledDate(),
						clientToday.of(workout.getClientId())));
	}

	private static void applyTime(Workout workout, Optional<BookingTime> time) {
		workout.setStartTime(time.map(BookingTime::start).orElse(null));
		workout.setDurationMinutes(time.map(BookingTime::durationMinutes).orElse(null));
	}

	private static ApiException notFound() {
		return new ApiException(HttpStatus.NOT_FOUND, "WORKOUT_NOT_FOUND");
	}

}
