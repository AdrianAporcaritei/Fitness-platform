package com.anafitlab.backend.nutrition.dto;

import java.time.LocalDate;
import java.util.List;

/**
 * One food diary day. mealDay, notes, totals.planned and target may be null. mealsTickable: the caller is the client,
 * the date is loggable, the day has a plan and the client's relationship with that plan's coach is ACTIVE.
 */
public record DiaryDayResponse(LocalDate date, LocalDate today, boolean loggable, ClientMealDayResponse mealDay,
		List<DiaryEntryResponse> extras, String notes, DiaryTotalsResponse totals, DayTargetResponse target,
		boolean mealsTickable) {
}
