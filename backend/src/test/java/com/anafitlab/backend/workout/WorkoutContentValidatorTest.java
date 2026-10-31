package com.anafitlab.backend.workout;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.tuple;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.stream.IntStream;

import org.junit.jupiter.api.Test;

import com.anafitlab.backend.common.error.FieldValidationException;
import com.anafitlab.backend.workout.dto.WorkoutExerciseRequest;
import com.anafitlab.backend.workout.dto.WorkoutRequest;
import com.anafitlab.backend.workout.dto.WorkoutSetRequest;
import com.anafitlab.backend.workout.entity.SetType;
import com.anafitlab.backend.workout.service.WorkoutContentValidator;

class WorkoutContentValidatorTest {

	private final WorkoutContentValidator validator = new WorkoutContentValidator();

	private final UUID squat = UUID.randomUUID();

	private WorkoutSetRequest set(String rpe) {
		return new WorkoutSetRequest(SetType.WORKING, 8, new BigDecimal("60"), rpe == null ? null : new BigDecimal(rpe));
	}

	private WorkoutExerciseRequest exercise(UUID id, Integer group, List<WorkoutSetRequest> sets) {
		return new WorkoutExerciseRequest(id, group, 90, null, sets);
	}

	private WorkoutExerciseRequest exercise() {
		return exercise(squat, null, List.of(set(null)));
	}

	private WorkoutRequest workout(List<WorkoutExerciseRequest> exercises) {
		return new WorkoutRequest("Leg day", null, exercises);
	}

	private FieldValidationException failure(WorkoutRequest request) {
		return (FieldValidationException) catchThrowable(request);
	}

	private Throwable catchThrowable(WorkoutRequest request) {
		try {
			validator.validate(request, Set.of(squat));
			return null;
		}
		catch (FieldValidationException e) {
			return e;
		}
	}

	@Test
	void emptyExercisesIsRequired() {
		assertThat(failure(workout(List.of())).errors())
				.extracting("field", "code").containsExactly(tuple("exercises", "REQUIRED"));
	}

	@Test
	void thirtyOneExercisesIsTooMany() {
		assertThatCode(() -> validator.validate(workout(IntStream.range(0, 30).mapToObj(i -> exercise()).toList()),
				Set.of(squat))).doesNotThrowAnyException();
		assertThat(failure(workout(IntStream.range(0, 31).mapToObj(i -> exercise()).toList())).errors())
				.extracting("field", "code").containsExactly(tuple("exercises", "TOO_MANY"));
	}

	@Test
	void emptySetsIsRequired() {
		assertThat(failure(workout(List.of(exercise(), exercise(squat, null, List.of())))).errors())
				.extracting("field", "code").containsExactly(tuple("exercises[1].sets", "REQUIRED"));
	}

	@Test
	void twentyOneSetsIsTooMany() {
		List<WorkoutSetRequest> twenty = IntStream.range(0, 20).mapToObj(i -> set(null)).toList();
		assertThatCode(() -> validator.validate(workout(List.of(exercise(squat, null, twenty))), Set.of(squat)))
				.doesNotThrowAnyException();
		List<WorkoutSetRequest> tooMany = new ArrayList<>(twenty);
		tooMany.add(set(null));
		assertThat(failure(workout(List.of(exercise(squat, null, tooMany)))).errors())
				.extracting("field", "code").containsExactly(tuple("exercises[0].sets", "TOO_MANY"));
	}

	@Test
	void exerciseNotInAllowedSet() {
		assertThat(failure(workout(List.of(exercise(), exercise(UUID.randomUUID(), null, List.of(set(null)))))).errors())
				.extracting("field", "code").containsExactly(tuple("exercises[1].exerciseId", "EXERCISE_NOT_AVAILABLE"));
	}

	@Test
	void rpeOffStep() {
		assertThat(failure(workout(List.of(exercise(squat, null, List.of(set("7.5"), set("7.3")))))).errors())
				.extracting("field", "code").containsExactly(tuple("exercises[0].sets[1].rpe", "OUT_OF_RANGE"));
		assertThatCode(() -> validator.validate(workout(List.of(exercise(squat, null, List.of(set("7.5"), set("7"), set(null))))),
				Set.of(squat))).doesNotThrowAnyException();
	}

	@Test
	void singleSupersetMember() {
		assertThat(failure(workout(List.of(exercise(squat, 1, List.of(set(null))), exercise()))).errors())
				.extracting("field", "code").containsExactly(tuple("exercises[0].supersetGroup", "SUPERSET_INVALID"));
	}

	@Test
	void reportsEveryViolationAtOnce() {
		WorkoutRequest request = workout(List.of(exercise(UUID.randomUUID(), null, List.of(set("7.3"))), exercise(squat, 2, List.of(set(null)))));
		assertThat(failure(request).errors()).extracting("field", "code").containsExactly(
				tuple("exercises[0].exerciseId", "EXERCISE_NOT_AVAILABLE"), tuple("exercises[0].sets[0].rpe", "OUT_OF_RANGE"),
				tuple("exercises[1].supersetGroup", "SUPERSET_INVALID"));
	}

	@Test
	void validRequestPasses() {
		WorkoutRequest request = workout(List.of(exercise(squat, 1, List.of(set("8"))), exercise(squat, 1, List.of(set(null))), exercise()));
		assertThatCode(() -> validator.validate(request, Set.of(squat))).doesNotThrowAnyException();
	}

}
