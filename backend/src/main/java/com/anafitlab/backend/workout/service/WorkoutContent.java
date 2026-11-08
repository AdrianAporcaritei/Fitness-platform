package com.anafitlab.backend.workout.service;

import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;

import org.springframework.stereotype.Component;

import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.workout.dto.ExerciseScope;
import com.anafitlab.backend.workout.dto.WorkoutExerciseRequest;
import com.anafitlab.backend.workout.dto.WorkoutExerciseResponse;
import com.anafitlab.backend.workout.dto.WorkoutRequest;
import com.anafitlab.backend.workout.dto.WorkoutResponse;
import com.anafitlab.backend.workout.dto.WorkoutSetRequest;
import com.anafitlab.backend.workout.dto.WorkoutSetResponse;
import com.anafitlab.backend.workout.entity.Exercise;
import com.anafitlab.backend.workout.entity.Workout;
import com.anafitlab.backend.workout.entity.WorkoutExercise;
import com.anafitlab.backend.workout.entity.WorkoutSet;
import com.anafitlab.backend.workout.repository.ExerciseRepository;
import com.anafitlab.backend.workout.repository.WorkoutRepository;
import com.anafitlab.backend.workout.util.SupersetGroups;

/** Workout content code shared by the library ({@link WorkoutService}) and the bookings. */
@Component
public class WorkoutContent {

	private final ExerciseRepository exercises;

	WorkoutContent(ExerciseRepository exercises) {
		this.exercises = exercises;
	}

	public static Set<UUID> requestedIds(WorkoutRequest request) {
		return request.exercises().stream().map(WorkoutExerciseRequest::exerciseId).collect(Collectors.toCollection(HashSet::new));
	}

	public static Set<UUID> exerciseIds(Workout workout) {
		return workout.getExercises().stream().map(WorkoutExercise::getExerciseId).collect(Collectors.toCollection(HashSet::new));
	}

	public Map<UUID, Exercise> visibleById(CurrentUser coach, Set<UUID> ids) {
		if (ids.isEmpty()) {
			return Map.of();
		}
		return exercises.findVisible(ids, coach.id()).stream().collect(Collectors.toMap(Exercise::getId, Function.identity()));
	}

	/**
	 * Validates the request against the workout's current content and replaces that content with it.
	 * Returns the exercises visible to the coach, for building the response. The caller touches and saves.
	 */
	public Map<UUID, Exercise> replaceContent(CurrentUser coach, Workout workout, WorkoutRequest request,
			WorkoutContentValidator validator, WorkoutRepository workouts) {
		Set<UUID> existing = exerciseIds(workout);
		Set<UUID> lookup = requestedIds(request);
		lookup.addAll(existing);
		Map<UUID, Exercise> visible = visibleById(coach, lookup);
		validator.validate(request, allowed(visible, existing));
		workout.getExercises().clear();
		workouts.flush();
		apply(workout, request);
		return visible;
	}

	/** Live visible exercises, plus deleted ones the workout already holds. */
	public static Set<UUID> allowed(Map<UUID, Exercise> visible, Set<UUID> alreadyInWorkout) {
		Set<UUID> allowed = new HashSet<>();
		visible.forEach((id, exercise) -> {
			if (exercise.getDeletedAt() == null || alreadyInWorkout.contains(id)) {
				allowed.add(id);
			}
		});
		return allowed;
	}

	public static void apply(Workout workout, WorkoutRequest request) {
		workout.setName(request.name());
		workout.setDescription(request.description());
		List<WorkoutExerciseRequest> items = request.exercises();
		List<Integer> groups = SupersetGroups.normalize(items.stream().map(WorkoutExerciseRequest::supersetGroup).toList());
		for (int i = 0; i < items.size(); i++) {
			WorkoutExerciseRequest item = items.get(i);
			WorkoutExercise exercise = new WorkoutExercise();
			exercise.setWorkout(workout);
			exercise.setExerciseId(item.exerciseId());
			exercise.setPosition(i + 1);
			exercise.setSupersetGroup(groups.get(i));
			exercise.setRestSeconds(item.restSeconds());
			exercise.setCoachNotes(item.coachNotes());
			for (int j = 0; j < item.sets().size(); j++) {
				WorkoutSetRequest setRequest = item.sets().get(j);
				WorkoutSet set = new WorkoutSet();
				set.setWorkoutExercise(exercise);
				set.setSetNumber(j + 1);
				set.setSetType(setRequest.setType());
				set.setPlannedReps(setRequest.reps());
				set.setPlannedWeightKg(setRequest.weightKg());
				set.setPlannedRpe(setRequest.rpe());
				exercise.getSets().add(set);
			}
			workout.getExercises().add(exercise);
		}
	}

	public static WorkoutResponse toResponse(Workout workout, Map<UUID, Exercise> details) {
		List<WorkoutExerciseResponse> items = workout.getExercises().stream().map(we -> {
			Exercise e = details.get(we.getExerciseId());
			List<WorkoutSetResponse> sets = we.getSets().stream()
				.map(s -> new WorkoutSetResponse(s.getSetType(), s.getPlannedReps(), s.getPlannedWeightKg(), s.getPlannedRpe(),
					s.getActualReps(), s.getActualWeightKg(), s.getActualRpe(), s.getCompletedAt()))
				.toList();
			return new WorkoutExerciseResponse(we.getExerciseId(), e.getName(), e.getPrimaryMuscleGroup(),
					e.getEquipment(), e.isGlobal() ? ExerciseScope.GLOBAL : ExerciseScope.MINE,
					e.getDeletedAt() != null, we.getSupersetGroup(), we.getRestSeconds(), we.getCoachNotes(), sets);
		}).toList();
		return new WorkoutResponse(workout.getId(), workout.getName(), workout.getDescription(), items,
				workout.getCreatedAt(), workout.getUpdatedAt());
	}

	/** Copies the exercises and sets of one workout into another (no name, owner or date). */
	public static void copyContent(Workout source, Workout target) {
		for (WorkoutExercise sourceExercise : source.getExercises()) {
			WorkoutExercise exercise = new WorkoutExercise();
			exercise.setWorkout(target);
			exercise.setExerciseId(sourceExercise.getExerciseId());
			exercise.setPosition(sourceExercise.getPosition());
			exercise.setSupersetGroup(sourceExercise.getSupersetGroup());
			exercise.setRestSeconds(sourceExercise.getRestSeconds());
			exercise.setCoachNotes(sourceExercise.getCoachNotes());
			for (WorkoutSet sourceSet : sourceExercise.getSets()) {
				WorkoutSet set = new WorkoutSet();
				set.setWorkoutExercise(exercise);
				set.setSetNumber(sourceSet.getSetNumber());
				set.setSetType(sourceSet.getSetType());
				set.setPlannedReps(sourceSet.getPlannedReps());
				set.setPlannedWeightKg(sourceSet.getPlannedWeightKg());
				set.setPlannedRpe(sourceSet.getPlannedRpe());
				exercise.getSets().add(set);
			}
			target.getExercises().add(exercise);
		}
	}

}
