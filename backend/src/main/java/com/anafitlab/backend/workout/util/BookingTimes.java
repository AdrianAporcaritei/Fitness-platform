package com.anafitlab.backend.workout.util;

import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.regex.Pattern;

import com.anafitlab.backend.common.error.FieldValidationException;
import com.anafitlab.backend.common.error.FieldValidationException.FieldViolation;

/** Parses and validates the optional start time and duration of a booking (client wall-clock time). */
public final class BookingTimes {

	private static final Pattern HH_MM = Pattern.compile("^([01]\\d|2[0-3]):[0-5]\\d$");

	private static final DateTimeFormatter FORMAT = DateTimeFormatter.ofPattern("HH:mm");

	private static final int MIN_DURATION = 5;

	private static final int MAX_DURATION = 600;

	private static final int MINUTES_PER_DAY = 24 * 60;

	public record BookingTime(LocalTime start, int durationMinutes) {
	}

	private BookingTimes() {
	}

	/** Empty when both are null; otherwise both must be valid and the booking must end by 24:00. */
	public static Optional<BookingTime> parse(String startTime, Integer durationMinutes) {
		if (startTime == null && durationMinutes == null) {
			return Optional.empty();
		}
		List<FieldViolation> errors = new ArrayList<>();
		LocalTime start = null;
		if (startTime == null) {
			errors.add(new FieldViolation("startTime", "REQUIRED"));
		}
		else if (HH_MM.matcher(startTime).matches()) {
			start = LocalTime.parse(startTime);
		}
		else {
			errors.add(new FieldViolation("startTime", "INVALID"));
		}
		boolean durationValid = false;
		if (durationMinutes == null) {
			errors.add(new FieldViolation("durationMinutes", "REQUIRED"));
		}
		else if (durationMinutes < MIN_DURATION || durationMinutes > MAX_DURATION) {
			errors.add(new FieldViolation("durationMinutes", "OUT_OF_RANGE"));
		}
		else {
			durationValid = true;
		}
		if (start != null && durationValid
				&& start.getHour() * 60 + start.getMinute() + durationMinutes > MINUTES_PER_DAY) {
			errors.add(new FieldViolation("durationMinutes", "OUT_OF_RANGE"));
		}
		if (!errors.isEmpty()) {
			throw new FieldValidationException(errors);
		}
		return Optional.of(new BookingTime(start, durationMinutes));
	}

	public static String format(LocalTime time) {
		return time == null ? null : time.format(FORMAT);
	}

}
