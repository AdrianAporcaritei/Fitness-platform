package com.anafitlab.backend.workout.service;

import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.common.error.ApiException;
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
import com.anafitlab.backend.workout.util.DuplicateNames;
import com.anafitlab.backend.workout.util.SupersetGroups;

@Service
public class WorkoutService {

	private final WorkoutRepository workouts;

	private final ExerciseRepository exercises;

	private final WorkoutContentValidator validator;

	WorkoutService(WorkoutRepository workouts, ExerciseRepository exercises, WorkoutContentValidator validator) {
		this.workouts = workouts;
		this.exercises = exercises;
		this.validator = validator;
	}

	@Transactional(readOnly = true)
	public WorkoutResponse get(CurrentUser coach, UUID id) {
		Workout workout = load(coach, id);
		return toResponse(workout, visibleById(coach, exerciseIds(workout)));
	}

	@Transactional
	public WorkoutResponse create(CurrentUser coach, WorkoutRequest request) {
		validator.checkExerciseCount(request);
		Map<UUID, Exercise> visible = visibleById(coach, requestedIds(request));
		validator.validate(request, allowed(visible, Set.of()));
		Workout workout = new Workout();
		workout.setCoachId(coach.id());
		apply(workout, request);
		return toResponse(workouts.saveAndFlush(workout), visible);
	}

	@Transactional
	public WorkoutResponse update(CurrentUser coach, UUID id, WorkoutRequest request) {
		validator.checkExerciseCount(request);
		Workout workout = loadForUpdate(coach, id);
		Set<UUID> existing = exerciseIds(workout);
		Set<UUID> lookup = requestedIds(request);
		lookup.addAll(existing);
		Map<UUID, Exercise> visible = visibleById(coach, lookup);
		validator.validate(request, allowed(visible, existing));
		workout.getExercises().clear();
		workouts.flush();
		apply(workout, request);
		workout.touch();
		Workout saved = workouts.saveAndFlush(workout);
		return toResponse(saved, visible);
	}

	@Transactional
	public void delete(CurrentUser coach, UUID id) {
		workouts.delete(loadForUpdate(coach, id));
	}

	@Transactional
	public WorkoutResponse duplicate(CurrentUser coach, UUID id) {
		Workout source = load(coach, id);
		Workout copy = new Workout();
		copy.setCoachId(coach.id());
		copy.setName(DuplicateNames.copyOf(source.getName()));
		copy.setDescription(source.getDescription());
		for (WorkoutExercise sourceExercise : source.getExercises()) {
			WorkoutExercise exercise = new WorkoutExercise();
			exercise.setWorkout(copy);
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
			copy.getExercises().add(exercise);
		}
		return toResponse(workouts.saveAndFlush(copy), visibleById(coach, exerciseIds(copy)));
	}

	private Workout load(CurrentUser coach, UUID id) {
		return workouts.findByIdAndCoachIdAndClientIdIsNull(id, coach.id())
			.orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "WORKOUT_NOT_FOUND"));
	}

	/** Serializes concurrent saves of one workout; the last save wins. */
	private Workout loadForUpdate(CurrentUser coach, UUID id) {
		return workouts.findForUpdateByIdAndCoachIdAndClientIdIsNull(id, coach.id())
			.orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "WORKOUT_NOT_FOUND"));
	}

	private static Set<UUID> requestedIds(WorkoutRequest request) {
		return request.exercises().stream().map(WorkoutExerciseRequest::exerciseId).collect(Collectors.toCollection(HashSet::new));
	}

	private static Set<UUID> exerciseIds(Workout workout) {
		return workout.getExercises().stream().map(WorkoutExercise::getExerciseId).collect(Collectors.toCollection(HashSet::new));
	}

	private Map<UUID, Exercise> visibleById(CurrentUser coach, Set<UUID> ids) {
		if (ids.isEmpty()) {
			return Map.of();
		}
		return exercises.findVisible(ids, coach.id()).stream().collect(Collectors.toMap(Exercise::getId, Function.identity()));
	}

	/** Live visible exercises, plus deleted ones the workout already holds. */
	private static Set<UUID> allowed(Map<UUID, Exercise> visible, Set<UUID> alreadyInWorkout) {
		Set<UUID> allowed = new HashSet<>();
		visible.forEach((id, exercise) -> {
			if (exercise.getDeletedAt() == null || alreadyInWorkout.contains(id)) {
				allowed.add(id);
			}
		});
		return allowed;
	}

	private static void apply(Workout workout, WorkoutRequest request) {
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

	private static WorkoutResponse toResponse(Workout workout, Map<UUID, Exercise> details) {
		List<WorkoutExerciseResponse> items = workout.getExercises().stream().map(we -> {
			Exercise e = details.get(we.getExerciseId());
			List<WorkoutSetResponse> sets = we.getSets().stream()
				.map(s -> new WorkoutSetResponse(s.getSetType(), s.getPlannedReps(), s.getPlannedWeightKg(), s.getPlannedRpe()))
				.toList();
			return new WorkoutExerciseResponse(we.getExerciseId(), e.getName(), e.getPrimaryMuscleGroup(),
					e.getEquipment(), e.isGlobal() ? ExerciseScope.GLOBAL : ExerciseScope.MINE,
					e.getDeletedAt() != null, we.getSupersetGroup(), we.getRestSeconds(), we.getCoachNotes(), sets);
		}).toList();
		return new WorkoutResponse(workout.getId(), workout.getName(), workout.getDescription(), items,
				workout.getCreatedAt(), workout.getUpdatedAt());
	}

}
