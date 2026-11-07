package com.anafitlab.backend.workout.util;

import java.time.LocalDate;
import java.time.temporal.ChronoUnit;

/** Day arithmetic for plans: dayIndex = (week - 1) * 7 + weekday, weekday 0 is Monday. */
public final class PlanDays {

	public static final int DAYS_PER_WEEK = 7;

	public static final int MAX_WEEKS = 52;

	public static final int MAX_PER_DAY = 5;

	private PlanDays() {
	}

	/** 1-based week of a day index. */
	public static int week(int dayIndex) {
		return dayIndex / DAYS_PER_WEEK + 1;
	}

	/** 0 = Monday. */
	public static int weekday(int dayIndex) {
		return dayIndex % DAYS_PER_WEEK;
	}

	public static int firstDay(int week) {
		return (week - 1) * DAYS_PER_WEEK;
	}

	public static boolean inRange(int dayIndex, int weeks) {
		return dayIndex >= 0 && dayIndex < weeks * DAYS_PER_WEEK;
	}

	/** The calendar date of a day of a client plan. */
	public static LocalDate dateOf(LocalDate start, int dayIndex) {
		return start.plusDays(dayIndex);
	}

	/** The last day of a client plan. */
	public static LocalDate endDate(LocalDate start, int weeks) {
		return start.plusDays((long) weeks * DAYS_PER_WEEK - 1);
	}

	/** Days from the plan's start to a date; the inverse of {@link #dateOf}. */
	public static long dayIndexOf(LocalDate start, LocalDate date) {
		return ChronoUnit.DAYS.between(start, date);
	}

}
