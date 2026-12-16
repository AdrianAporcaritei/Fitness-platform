package com.anafitlab.backend.review.service;

import java.time.DayOfWeek;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.temporal.TemporalAdjusters;

import org.springframework.http.HttpStatus;

import com.anafitlab.backend.common.error.ApiException;

/** Pure week rules for weekly reviews (weeks start on Monday). */
public final class ReviewWeeks {

	private ReviewWeeks() {
	}

	public static LocalDate monday(LocalDate day) {
		return day.with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
	}

	/** The Monday of the week the relationship started, in the client's zone. */
	public static LocalDate firstWeekStart(Instant startedAt, ZoneId zone) {
		return monday(startedAt.atZone(zone).toLocalDate());
	}

	/** Not a Monday, then in the future, then before the relationship; each a 400. */
	public static void check(LocalDate weekStart, LocalDate currentWeekStart, LocalDate firstWeekStart) {
		if (weekStart.getDayOfWeek() != DayOfWeek.MONDAY) {
			throw new ApiException(HttpStatus.BAD_REQUEST, "WEEK_NOT_MONDAY");
		}
		if (weekStart.isAfter(currentWeekStart)) {
			throw new ApiException(HttpStatus.BAD_REQUEST, "WEEK_IN_FUTURE");
		}
		if (weekStart.isBefore(firstWeekStart)) {
			throw new ApiException(HttpStatus.BAD_REQUEST, "WEEK_BEFORE_RELATIONSHIP");
		}
	}

}
