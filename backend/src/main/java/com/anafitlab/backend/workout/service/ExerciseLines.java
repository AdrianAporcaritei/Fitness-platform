package com.anafitlab.backend.workout.service;

import java.math.BigDecimal;
import java.util.List;
import java.util.Objects;

/** Collapses an exercise's sets into an {@link ExerciseLine}. */
public final class ExerciseLines {

	/** The reps and weight of one set (planned or logged). */
	public record SetValues(Integer reps, BigDecimal kg) {
	}

	private ExerciseLines() {
	}

	/** Reps are kept when all sets share them, kg when all sets share a weight; otherwise they are null. */
	public static ExerciseLine summarize(String name, List<SetValues> sets) {
		if (sets.isEmpty()) {
			return new ExerciseLine(name, 0, null, null);
		}
		SetValues first = sets.get(0);
		boolean sameReps = sets.stream().allMatch(s -> Objects.equals(s.reps(), first.reps()));
		boolean sameKg = first.kg() != null
				&& sets.stream().allMatch(s -> s.kg() != null && s.kg().compareTo(first.kg()) == 0);
		return new ExerciseLine(name, sets.size(), sameReps ? first.reps() : null, sameKg ? first.kg() : null);
	}

}
