package com.anafitlab.backend.workout.service;

import java.time.Clock;
import java.util.List;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.workout.dto.ExerciseRequest;
import com.anafitlab.backend.workout.dto.ExerciseResponse;
import com.anafitlab.backend.workout.entity.Exercise;
import com.anafitlab.backend.workout.entity.MuscleGroup;
import com.anafitlab.backend.workout.repository.ExerciseRepository;
import com.anafitlab.backend.workout.util.DuplicateNames;

@Service
public class ExerciseService {

	private final ExerciseRepository exercises;

	private final Clock clock;

	ExerciseService(ExerciseRepository exercises, Clock clock) {
		this.exercises = exercises;
		this.clock = clock;
	}

	@Transactional(readOnly = true)
	public ExerciseResponse get(CurrentUser coach, UUID id) {
		return ExerciseResponse.of(loadReadable(coach, id));
	}

	@Transactional
	public ExerciseResponse create(CurrentUser coach, ExerciseRequest request) {
		Exercise exercise = new Exercise();
		exercise.setOwnerId(coach.id());
		apply(exercise, request);
		return ExerciseResponse.of(exercises.save(exercise));
	}

	@Transactional
	public ExerciseResponse update(CurrentUser coach, UUID id, ExerciseRequest request) {
		Exercise exercise = loadWritable(coach, id);
		apply(exercise, request);
		return ExerciseResponse.of(exercises.save(exercise));
	}

	@Transactional
	public void delete(CurrentUser coach, UUID id) {
		loadWritable(coach, id).setDeletedAt(clock.instant());
	}

	@Transactional
	public ExerciseResponse duplicate(CurrentUser coach, UUID id) {
		Exercise source = loadReadable(coach, id);
		if (source.getDeletedAt() != null) {
			throw notFound();
		}
		Exercise copy = new Exercise();
		copy.setOwnerId(coach.id());
		copy.setName(DuplicateNames.copyOf(source.getName()));
		copy.setPrimaryMuscleGroup(source.getPrimaryMuscleGroup());
		copy.setSecondaryMuscleGroups(List.copyOf(source.getSecondaryMuscleGroups()));
		copy.setEquipment(source.getEquipment());
		copy.setInstructions(source.getInstructions());
		copy.setVideoUrl(source.getVideoUrl());
		return ExerciseResponse.of(exercises.save(copy));
	}

	private void apply(Exercise exercise, ExerciseRequest request) {
		exercise.setName(request.name());
		exercise.setPrimaryMuscleGroup(request.primaryMuscleGroup());
		exercise.setSecondaryMuscleGroups(request.secondaryMuscleGroups().stream().map(MuscleGroup::name).toList());
		exercise.setEquipment(request.equipment());
		exercise.setInstructions(request.instructions());
	}

	/** One of the coach's own live exercises; a global one is read-only, a deleted one is gone. */
	private Exercise loadWritable(CurrentUser coach, UUID id) {
		Exercise exercise = loadReadable(coach, id);
		if (exercise.isGlobal()) {
			throw new ApiException(HttpStatus.FORBIDDEN, "EXERCISE_READ_ONLY");
		}
		if (exercise.getDeletedAt() != null) {
			throw notFound();
		}
		return exercise;
	}

	private static ApiException notFound() {
		return new ApiException(HttpStatus.NOT_FOUND, "EXERCISE_NOT_FOUND");
	}

	/** A global exercise or one of the coach's own (deleted included); anything else is not found. */
	Exercise loadReadable(CurrentUser coach, UUID id) {
		return exercises.findById(id)
			.filter(e -> e.isGlobal() || coach.id().equals(e.getOwnerId()))
			.orElseThrow(ExerciseService::notFound);
	}

}
