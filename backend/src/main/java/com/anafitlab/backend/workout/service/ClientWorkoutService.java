package com.anafitlab.backend.workout.service;

import java.time.LocalDate;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.client.entity.CoachClient;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.client.repository.CoachClientRepository;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.profile.service.ClientToday;
import com.anafitlab.backend.workout.dto.ClientTodayResponse;
import com.anafitlab.backend.workout.dto.ClientWorkoutExerciseResponse;
import com.anafitlab.backend.workout.dto.ClientWorkoutPage;
import com.anafitlab.backend.workout.dto.ClientWorkoutResponse;
import com.anafitlab.backend.workout.dto.ClientWorkoutSetResponse;
import com.anafitlab.backend.workout.dto.ClientWorkoutSummary;
import com.anafitlab.backend.workout.dto.LastTime;
import com.anafitlab.backend.workout.entity.Exercise;
import com.anafitlab.backend.workout.entity.Feedback;
import com.anafitlab.backend.workout.entity.Workout;
import com.anafitlab.backend.workout.entity.WorkoutPlan;
import com.anafitlab.backend.workout.entity.WorkoutExercise;
import com.anafitlab.backend.workout.entity.WorkoutSet;
import com.anafitlab.backend.workout.repository.ClientWorkoutQuery;
import com.anafitlab.backend.workout.repository.ExerciseRepository;
import com.anafitlab.backend.workout.repository.FeedbackRepository;
import com.anafitlab.backend.workout.repository.WorkoutPlanRepository;
import com.anafitlab.backend.workout.repository.WorkoutRepository;
import com.anafitlab.backend.workout.util.BookingTimes;

/** What a client sees of their own workouts. Reads work for any relationship status; canAct says if actions would. */
@Service
public class ClientWorkoutService {

	/** How far back a PLANNED workout still counts as "missed" on the home screen. */
	public static final int MISSED_DAYS = 14;

	private final WorkoutRepository workouts;

	private final ClientWorkoutQuery query;

	private final CoachClientRepository links;

	private final ExerciseRepository exercises;

	private final FeedbackRepository feedback;

	private final WorkoutPlanRepository plans;

	private final ClientToday clientToday;

	ClientWorkoutService(WorkoutRepository workouts, ClientWorkoutQuery query, CoachClientRepository links,
			ExerciseRepository exercises, FeedbackRepository feedback, WorkoutPlanRepository plans,
			ClientToday clientToday) {
		this.workouts = workouts;
		this.query = query;
		this.links = links;
		this.exercises = exercises;
		this.feedback = feedback;
		this.plans = plans;
		this.clientToday = clientToday;
	}

	@Transactional(readOnly = true)
	public ClientTodayResponse today(CurrentUser client) {
		LocalDate today = clientToday.of(client.id());
		Optional<CoachClient> link = links.findCurrentByClientId(client.id());
		boolean canAct = link.map(l -> l.getStatus() == RelationshipStatus.ACTIVE).orElse(false);
		// Only the current coach's in-progress workout counts; with no current coach there is none.
		ClientWorkoutSummary inProgress = link.flatMap(l -> query.inProgress(client.id(), l.getCoachId(), today))
			.orElse(null);
		// An earlier coach's workouts are frozen, so today and missed list only the current coach's (no Start or
		// Skip that would answer RELATIONSHIP_NOT_ACTIVE). With no current coach (canAct false) all are listed.
		UUID coachId = link.map(CoachClient::getCoachId).orElse(null);
		return new ClientTodayResponse(inProgress,
				query.onDate(client.id(), coachId, today, today),
				query.missed(client.id(), coachId, today.minusDays(MISSED_DAYS), today), canAct);
	}

	/** The current coach's id, or null with no current coach (then every workout is listed, read-only). */
	private UUID currentCoachId(CurrentUser client) {
		return links.findCurrentByClientId(client.id()).map(CoachClient::getCoachId).orElse(null);
	}

	@Transactional(readOnly = true)
	public ClientWorkoutPage upcoming(CurrentUser client, int page, int size) {
		return query.upcoming(client.id(), currentCoachId(client), clientToday.of(client.id()), page, size);
	}

	@Transactional(readOnly = true)
	public ClientWorkoutPage history(CurrentUser client, int page, int size) {
		return query.history(client.id(), currentCoachId(client), clientToday.of(client.id()), page, size);
	}

	@Transactional(readOnly = true)
	public ClientWorkoutResponse get(CurrentUser client, UUID id) {
		Workout workout = workouts.findByIdAndClientId(id, client.id()).orElseThrow(ClientWorkoutService::notFound);
		return toResponse(workout, clientToday.of(client.id()), canAct(workout));
	}

	/** Active relationship with the workout's own coach (non-locking read). */
	boolean canAct(Workout workout) {
		return links.findCurrentByClientId(workout.getClientId())
			.filter(link -> link.getCoachId().equals(workout.getCoachId()))
			.map(CoachClient::getStatus)
			.filter(RelationshipStatus.ACTIVE::equals)
			.isPresent();
	}

	/** The full response for a workout of the caller; used by the reads and by the actions. */
	public ClientWorkoutResponse toResponse(Workout workout, LocalDate today, boolean canAct) {
		Set<UUID> exerciseIds = workout.getExercises().stream().map(WorkoutExercise::getExerciseId)
			.collect(Collectors.toCollection(HashSet::new));
		Map<UUID, Exercise> details = exerciseIds.isEmpty() ? Map.of()
				: exercises.findVisible(exerciseIds, workout.getCoachId()).stream()
					.collect(Collectors.toMap(Exercise::getId, Function.identity()));
		Map<UUID, LastTime> lastTimes = query.lastTime(workout.getClientId(), workout.getId(), exerciseIds);

		List<ClientWorkoutExerciseResponse> items = workout.getExercises().stream().map(we -> {
			List<ClientWorkoutSetResponse> sets = we.getSets().stream().map(ClientWorkoutService::toSetResponse)
				.toList();
			return new ClientWorkoutExerciseResponse(we.getId(), we.getExerciseId(),
					details.get(we.getExerciseId()).getName(), we.getPosition(), we.getSupersetGroup(),
					we.getRestSeconds(), we.getCoachNotes(), lastTimes.get(we.getExerciseId()), sets);
		}).toList();
		int setCount = items.stream().mapToInt(e -> e.sets().size()).sum();
		int doneSetCount = (int) items.stream().flatMap(e -> e.sets().stream()).filter(ClientWorkoutSetResponse::done)
			.count();
		String planName = workout.getWorkoutPlanId() == null ? null
				: plans.findById(workout.getWorkoutPlanId()).map(WorkoutPlan::getName).orElse(null);
		Integer rating = feedback.findByWorkoutId(workout.getId()).map(Feedback::getRating).orElse(null);
		return new ClientWorkoutResponse(workout.getId(), workout.getName(), workout.getScheduledDate(),
				BookingTimes.format(workout.getStartTime()), workout.getDurationMinutes(), workout.getStatus(),
				WorkoutTransitions.missed(workout.getStatus(), workout.getScheduledDate(), today), planName,
				items.size(), setCount, doneSetCount, workout.getPerceivedExertion(), rating,
				workout.getDescription(), workout.getStartedAt(), workout.getCompletedAt(), workout.getClientNotes(),
				canAct, items);
	}

	static ClientWorkoutSetResponse toSetResponse(WorkoutSet s) {
		return new ClientWorkoutSetResponse(s.getId(), s.getSetNumber(), s.getSetType(), s.getPlannedReps(),
				s.getPlannedWeightKg(), s.getPlannedRpe(), s.isDone(), s.getActualReps(), s.getActualWeightKg(),
				s.getActualRpe(), s.getCompletedAt());
	}

	static ApiException notFound() {
		return new ApiException(HttpStatus.NOT_FOUND, "WORKOUT_NOT_FOUND");
	}

}
