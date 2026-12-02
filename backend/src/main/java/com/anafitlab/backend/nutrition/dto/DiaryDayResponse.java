package com.anafitlab.backend.nutrition.dto;

import java.time.LocalDate;
import java.util.List;

/** One food diary day. mealDay, notes, totals.planned and target may be null. */
public record DiaryDayResponse(LocalDate date, LocalDate today, boolean loggable, ClientMealDayResponse mealDay,
		List<DiaryEntryResponse> extras, String notes, DiaryTotalsResponse totals, DayTargetResponse target) {
}
