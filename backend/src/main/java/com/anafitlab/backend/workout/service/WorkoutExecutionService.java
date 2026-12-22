package com.anafitlab.backend.workout.service;

import java.time.Clock;
import java.time.Instant;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.Optional;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.client.entity.CoachClient;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.client.repository.CoachClientRepository;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.error.FieldValidationException;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.notification.dto.NotificationPayload;
import com.anafitlab.backend.notification.dto.NotificationType;
import com.anafitlab.backend.notification.service.NotificationService;
import com.anafitlab.backend.profile.service.ClientToday;
import com.anafitlab.backend.workout.dto.ClientWorkoutResponse;
import com.anafitlab.backend.workout.dto.ClientWorkoutSetResponse;
import com.anafitlab.backend.workout.dto.FinishWorkoutRequest;
import com.anafitlab.backend.workout.dto.LogSetRequest;
import com.anafitlab.backend.workout.dto.RateWorkoutRequest;
import com.anafitlab.backend.workout.dto.SkipWorkoutRequest;
import com.anafitlab.backend.workout.entity.Feedback;
import com.anafitlab.backend.workout.entity.Workout;
import com.anafitlab.backend.workout.entity.WorkoutSet;
import com.anafitlab.backend.workout.entity.WorkoutStatus;
import com.anafitlab.backend.workout.repository.FeedbackRepository;
import com.anafitlab.backend.workout.repository.WorkoutRepository;
import com.anafitlab.backend.workout.service.WorkoutTransitions.Action;

/**
 * What a client does with their own workout: start, cancel, skip, log sets, finish and rate. Every action locks the
 * client's current coach_client row, then the workout, so a client's actions run one at a time; then it checks the
 * relationship is ACTIVE with the workout's coach, the status transition, and the action's own rules.
 */
@Service
public class WorkoutExecutionService {

	private final WorkoutRepository workouts;

	private final CoachClientRepository links;

	private final FeedbackRepository feedback;

	private final ClientWorkoutService reads;

	private final ClientToday clientToday;

	private final Clock clock;

	private final NotificationService notifications;

	WorkoutExecutionService(WorkoutRepository workouts, CoachClientRepository links, FeedbackRepository feedback,
			ClientWorkoutService reads, ClientToday clientToday, Clock clock, NotificationService notifications) {
		this.workouts = workouts;
		this.links = links;
		this.feedback = feedback;
		this.reads = reads;
		this.clientToday = clientToday;
		this.clock = clock;
		this.notifications = notifications;
	}

	@Transactional
	public ClientWorkoutResponse start(CurrentUser client, UUID id) {
		Locked locked = lock(client, id, Action.START);
		Workout workout = locked.workout();
		LocalDate today = clientToday.of(client.id());
		requireDue(workout, today);
		// One in progress per client, counting only the current coach's workouts (the link is locked and is this
		// workout's coach); an earlier coach's in-progress workout stays frozen and blocks nothing.
		if (workouts.existsByClientIdAndCoachIdAndStatus(client.id(), workout.getCoachId(),
				WorkoutStatus.IN_PROGRESS)) {
			throw conflict("ANOTHER_WORKOUT_IN_PROGRESS");
		}
		workout.setStatus(locked.next());
		workout.setStartedAt(now());
		return save(workout, today);
	}

	@Transactional
	public ClientWorkoutResponse cancel(CurrentUser client, UUID id) {
		Locked locked = lock(client, id, Action.CANCEL);
		Workout workout = locked.workout();
		if (doneSets(workout) > 0) {
			throw conflict("SETS_LOGGED");
		}
		workout.setStatus(locked.next());
		workout.setStartedAt(null);
		return save(workout, clientToday.of(client.id()));
	}

	@Transactional
	public ClientWorkoutResponse skip(CurrentUser client, UUID id, SkipWorkoutRequest request) {
		Locked locked = lock(client, id, Action.SKIP);
		Workout workout = locked.workout();
		LocalDate today = clientToday.of(client.id());
		requireDue(workout, today);
		workout.setStatus(locked.next());
		workout.setClientNotes(request == null ? null : request.reason());
		notifications.notify(client.id(), workout.getCoachId(), NotificationType.WORKOUT_SKIPPED,
				NotificationPayload.workoutSkipped(workout.getId(), workout.getName()));
		return save(workout, today);
	}

	@Transactional
	public ClientWorkoutSetResponse logSet(CurrentUser client, UUID id, UUID setId, LogSetRequest request) {
		boolean done = request.done();
		if (done && request.actualReps() == null) {
			throw FieldValidationException.of("actualReps", "REQUIRED");
		}
		if (done && !WorkoutContentValidator.isRpeStep(request.actualRpe())) {
			throw FieldValidationException.of("actualRpe", "OUT_OF_RANGE");
		}
		Workout workout = lock(client, id, Action.LOG_SET).workout();
		WorkoutSet set = workout.getExercises().stream()
			.flatMap(exercise -> exercise.getSets().stream())
			.filter(candidate -> candidate.getId().equals(setId))
			.findFirst()
			.orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "WORKOUT_SET_NOT_FOUND"));
		if (done) {
			set.setActualReps(request.actualReps());
			set.setActualWeightKg(request.actualWeightKg());
			set.setActualRpe(request.actualRpe());
			if (!set.isDone()) {
				set.setCompletedAt(now());
			}
		}
		else {
			set.setActualReps(null);
			set.setActualWeightKg(null);
			set.setActualRpe(null);
			set.setCompletedAt(null);
		}
		workout.touch();
		workouts.saveAndFlush(workout);
		return ClientWorkoutService.toSetResponse(set);
	}

	@Transactional
	public ClientWorkoutResponse finish(CurrentUser client, UUID id, FinishWorkoutRequest request) {
		Locked locked = lock(client, id, Action.FINISH);
		Workout workout = locked.workout();
		if (doneSets(workout) == 0) {
			throw conflict("NO_SETS_LOGGED");
		}
		Instant now = now();
		workout.setStatus(locked.next());
		workout.setCompletedAt(now);
		if (request != null) {
			workout.setPerceivedExertion(request.perceivedExertion());
			workout.setClientNotes(request.comment());
			if (request.rating() != null) {
				feedback.save(new Feedback(workout.getId(), client.id(), workout.getCoachId(), request.rating(), now));
			}
		}
		notifications.notify(client.id(), workout.getCoachId(), NotificationType.WORKOUT_COMPLETED,
				NotificationPayload.workoutCompleted(workout.getId(), workout.getName(),
						request == null ? null : request.rating()));
		return save(workout, clientToday.of(client.id()));
	}

	@Transactional
	public ClientWorkoutResponse rate(CurrentUser client, UUID id, RateWorkoutRequest request) {
		Workout workout = lock(client, id, Action.RATE).workout();
		if (feedback.existsByWorkoutId(workout.getId())) {
			throw conflict("ALREADY_RATED");
		}
		feedback.saveAndFlush(new Feedback(workout.getId(), client.id(), workout.getCoachId(), request.rating(), now()));
		return reads.toResponse(workout, clientToday.of(client.id()), true);
	}

	/** The workout after it passed the shared checks, with the status the action moves it to. */
	private record Locked(Workout workout, WorkoutStatus next) {
	}

	/** Lock link, lock workout (404), relationship ACTIVE with the workout's coach, then the status transition. */
	private Locked lock(CurrentUser client, UUID id, Action action) {
		Optional<CoachClient> link = links.findCurrentByClientIdForUpdate(client.id());
		Workout workout = workouts.findForUpdateByIdAndClientId(id, client.id())
			.orElseThrow(ClientWorkoutService::notFound);
		boolean active = link.filter(l -> l.getCoachId().equals(workout.getCoachId()))
			.map(CoachClient::getStatus)
			.filter(RelationshipStatus.ACTIVE::equals)
			.isPresent();
		if (!active) {
			throw conflict("RELATIONSHIP_NOT_ACTIVE");
		}
		return new Locked(workout, WorkoutTransitions.next(workout.getStatus(), action));
	}

	/** A workout dated after the client's today can't be started or skipped yet. */
	private static void requireDue(Workout workout, LocalDate today) {
		if (workout.getScheduledDate().isAfter(today)) {
			throw conflict("WORKOUT_NOT_STARTED_YET");
		}
	}

	private static long doneSets(Workout workout) {
		return workout.getExercises().stream()
			.flatMap(exercise -> exercise.getSets().stream())
			.filter(WorkoutSet::isDone)
			.count();
	}

	private ClientWorkoutResponse save(Workout workout, LocalDate today) {
		workouts.saveAndFlush(workout);
		return reads.toResponse(workout, today, true);
	}

	private Instant now() {
		return clock.instant().truncatedTo(ChronoUnit.MICROS);
	}

	private static ApiException conflict(String code) {
		return new ApiException(HttpStatus.CONFLICT, code);
	}

}
