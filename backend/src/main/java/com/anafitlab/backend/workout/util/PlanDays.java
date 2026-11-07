package com.anafitlab.backend.workout.util;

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

}
