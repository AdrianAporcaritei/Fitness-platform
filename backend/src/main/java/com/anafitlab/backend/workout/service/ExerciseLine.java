package com.anafitlab.backend.workout.service;

import java.math.BigDecimal;

/** One exercise as a short line: its name and set count, with reps and kg only when every set agrees. */
public record ExerciseLine(String name, int sets, Integer reps, BigDecimal kg) {
}
