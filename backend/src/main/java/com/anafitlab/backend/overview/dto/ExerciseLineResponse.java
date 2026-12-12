package com.anafitlab.backend.overview.dto;

import java.math.BigDecimal;

/** reps and kg are set only when every set shares them. */
public record ExerciseLineResponse(String name, int sets, Integer reps, BigDecimal kg) {
}
