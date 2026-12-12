package com.anafitlab.backend.workout;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertNull;

import java.math.BigDecimal;
import java.util.List;

import org.junit.jupiter.api.Test;

import com.anafitlab.backend.workout.service.ExerciseLine;
import com.anafitlab.backend.workout.service.ExerciseLines;
import com.anafitlab.backend.workout.service.ExerciseLines.SetValues;

class ExerciseLinesTest {

	private static SetValues set(Integer reps, String kg) {
		return new SetValues(reps, kg == null ? null : new BigDecimal(kg));
	}

	@Test
	void uniformSetsGiveRepsAndKg() {
		ExerciseLine line = ExerciseLines.summarize("Back squat",
				List.of(set(6, "90"), set(6, "90.00"), set(6, "90"), set(6, "90")));

		assertEquals("Back squat", line.name());
		assertEquals(4, line.sets());
		assertEquals(6, line.reps());
		assertEquals(0, new BigDecimal("90").compareTo(line.kg()));
	}

	@Test
	void mixedRepsGiveSetsOnly() {
		ExerciseLine line = ExerciseLines.summarize("Press", List.of(set(8, "60"), set(6, "70")));

		assertEquals(2, line.sets());
		assertNull(line.reps());
		assertNull(line.kg());
	}

	@Test
	void sameRepsMixedKgKeepsReps() {
		ExerciseLine line = ExerciseLines.summarize("Curl", List.of(set(10, "20"), set(10, "22.5")));

		assertEquals(10, line.reps());
		assertNull(line.kg());
	}

	@Test
	void noKgKeepsReps() {
		ExerciseLine line = ExerciseLines.summarize("Push-up", List.of(set(12, null), set(12, null), set(12, null)));

		assertEquals(3, line.sets());
		assertEquals(12, line.reps());
		assertNull(line.kg());
	}

	@Test
	void noSetsGiveZero() {
		ExerciseLine line = ExerciseLines.summarize("Row", List.of());

		assertEquals(0, line.sets());
		assertNull(line.reps());
		assertNull(line.kg());
	}

}
