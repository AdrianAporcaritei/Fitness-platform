package com.anafitlab.backend.review.service;

import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;

import org.springframework.http.HttpStatus;

import com.anafitlab.backend.common.error.ApiException;

/** Pure day rules for daily nutrition feedback. */
public final class ReviewDays {

	private ReviewDays() {
	}

	/** The day the relationship started, in the client's zone. */
	public static LocalDate firstDay(Instant startedAt, ZoneId zone) {
		return startedAt.atZone(zone).toLocalDate();
	}

	/** True when {@link #check} would pass. */
	public static boolean allowed(LocalDate day, LocalDate today, LocalDate firstDay) {
		return !day.isAfter(today) && !day.isBefore(firstDay);
	}

	/** In the future, then before the relationship; each a 400. */
	public static void check(LocalDate day, LocalDate today, LocalDate firstDay) {
		if (day.isAfter(today)) {
			throw new ApiException(HttpStatus.BAD_REQUEST, "DAY_IN_FUTURE");
		}
		if (day.isBefore(firstDay)) {
			throw new ApiException(HttpStatus.BAD_REQUEST, "DAY_BEFORE_RELATIONSHIP");
		}
	}

}
