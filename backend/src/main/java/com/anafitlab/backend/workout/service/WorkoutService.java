package com.anafitlab.backend.workout.service;

import java.util.Map;
import java.util.Set;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.workout.dto.WorkoutRequest;
import com.anafitlab.backend.workout.dto.WorkoutResponse;
import com.anafitlab.backend.workout.entity.Exercise;
import com.anafitlab.backend.workout.entity.Workout;
import com.anafitlab.backend.workout.repository.WorkoutRepository;
import com.anafitlab.backend.workout.util.DuplicateNames;

@Service
public class WorkoutService {

	private final WorkoutRepository workouts;

	private final WorkoutContent content;

	private final WorkoutContentValidator validator;

	WorkoutService(WorkoutRepository workouts, WorkoutContent content, WorkoutContentValidator validator) {
		this.workouts = workouts;
		this.content = content;
		this.validator = validator;
	}

	@Transactional(readOnly = true)
	public WorkoutResponse get(CurrentUser coach, UUID id) {
		Workout workout = load(coach, id);
		return WorkoutContent.toResponse(workout, content.visibleById(coach, WorkoutContent.exerciseIds(workout)));
	}

	@Transactional
	public WorkoutResponse create(CurrentUser coach, WorkoutRequest request) {
		validator.checkExerciseCount(request);
		Map<UUID, Exercise> visible = content.visibleById(coach, WorkoutContent.requestedIds(request));
		validator.validate(request, WorkoutContent.allowed(visible, Set.of()));
		Workout workout = new Workout();
		workout.setCoachId(coach.id());
		WorkoutContent.apply(workout, request);
		return WorkoutContent.toResponse(workouts.saveAndFlush(workout), visible);
	}

	@Transactional
	public WorkoutResponse update(CurrentUser coach, UUID id, WorkoutRequest request) {
		validator.checkExerciseCount(request);
		Workout workout = loadForUpdate(coach, id);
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
		return WorkoutContent.toResponse(saved, visible);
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
		WorkoutContent.copyContent(source, copy);
		return WorkoutContent.toResponse(workouts.saveAndFlush(copy), content.visibleById(coach, WorkoutContent.exerciseIds(copy)));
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

}
