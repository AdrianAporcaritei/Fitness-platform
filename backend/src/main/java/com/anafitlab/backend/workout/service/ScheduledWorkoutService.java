package com.anafitlab.backend.workout.service;

import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.repository.AppUserRepository;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.client.service.ClientAccessPolicy;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.workout.dto.BookWorkoutRequest;
import com.anafitlab.backend.workout.dto.ScheduledWorkoutRequest;
import com.anafitlab.backend.workout.dto.ScheduledWorkoutResponse;
import com.anafitlab.backend.workout.dto.WorkoutRequest;
import com.anafitlab.backend.workout.dto.WorkoutResponse;
import com.anafitlab.backend.workout.entity.Exercise;
import com.anafitlab.backend.workout.entity.Workout;
import com.anafitlab.backend.workout.entity.WorkoutStatus;
import com.anafitlab.backend.workout.repository.WorkoutRepository;
import com.anafitlab.backend.workout.util.BookingTimes;
import com.anafitlab.backend.workout.util.BookingTimes.BookingTime;

/** Workouts booked for a client on a day: a deep copy of a library workout that the coach can edit, move and delete. */
@Service
public class ScheduledWorkoutService {

	private final WorkoutRepository workouts;

	private final WorkoutContent content;

	private final WorkoutContentValidator validator;

	private final ClientAccessPolicy policy;

	private final AppUserRepository users;

	ScheduledWorkoutService(WorkoutRepository workouts, WorkoutContent content, WorkoutContentValidator validator,
			ClientAccessPolicy policy, AppUserRepository users) {
		this.workouts = workouts;
		this.content = content;
		this.validator = validator;
		this.policy = policy;
		this.users = users;
	}

	@Transactional
	public ScheduledWorkoutResponse book(CurrentUser coach, BookWorkoutRequest request) {
		Optional<BookingTime> time = BookingTimes.parse(request.startTime(), request.durationMinutes());
		policy.requireWriteAccess(coach, request.clientId());
		Workout source = workouts.findByIdAndCoachIdAndClientIdIsNull(request.workoutId(), coach.id())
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
		Workout workout = loadEditable(coach, id);
		Set<UUID> existing = WorkoutContent.exerciseIds(workout);
		Set<UUID> lookup = WorkoutContent.requestedIds(contentRequest);
		lookup.addAll(existing);
		Map<UUID, Exercise> visible = content.visibleById(coach, lookup);
		validator.validate(contentRequest, WorkoutContent.allowed(visible, existing));
		workout.getExercises().clear();
		workouts.flush();
		WorkoutContent.apply(workout, contentRequest);
		workout.setScheduledDate(request.scheduledDate());
		applyTime(workout, time);
		workout.touch();
		return toResponse(workouts.saveAndFlush(workout), RelationshipStatus.ACTIVE, visible);
	}

	@Transactional
	public void delete(CurrentUser coach, UUID id) {
		workouts.delete(loadEditable(coach, id));
	}

	/** Locks the booking, then checks write access (ACTIVE client), then that it is not COMPLETED. */
	private Workout loadEditable(CurrentUser coach, UUID id) {
		Workout workout = workouts.findForUpdateByIdAndCoachIdAndClientIdIsNotNull(id, coach.id())
			.orElseThrow(ScheduledWorkoutService::notFound);
		if (!policy.canWrite(coach, workout.getClientId())) {
			throw notFound();
		}
		if (workout.getStatus() == WorkoutStatus.COMPLETED) {
			throw new ApiException(HttpStatus.CONFLICT, "WORKOUT_COMPLETED");
		}
		return workout;
	}

	private ScheduledWorkoutResponse toResponse(Workout workout, RelationshipStatus relationship,
			Map<UUID, Exercise> details) {
		WorkoutResponse base = WorkoutContent.toResponse(workout, details);
		AppUser client = users.findById(workout.getClientId()).orElseThrow(ScheduledWorkoutService::notFound);
		return new ScheduledWorkoutResponse(base.id(), base.name(), base.description(), base.exercises(),
				base.createdAt(), base.updatedAt(), workout.getClientId(), client.getFirstName(),
				client.getLastName(), workout.getScheduledDate(), workout.getStatus(), relationship,
				BookingTimes.format(workout.getStartTime()), workout.getDurationMinutes(), client.getTimezone());
	}

	private static void applyTime(Workout workout, Optional<BookingTime> time) {
		workout.setStartTime(time.map(BookingTime::start).orElse(null));
		workout.setDurationMinutes(time.map(BookingTime::durationMinutes).orElse(null));
	}

	private static ApiException notFound() {
		return new ApiException(HttpStatus.NOT_FOUND, "WORKOUT_NOT_FOUND");
	}

}
