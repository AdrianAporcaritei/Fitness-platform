package com.anafitlab.backend.workout;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.time.LocalTime;

import org.junit.jupiter.api.Test;

import com.anafitlab.backend.common.error.FieldValidationException;
import com.anafitlab.backend.common.error.FieldValidationException.FieldViolation;
import com.anafitlab.backend.workout.util.BookingTimes;
import com.anafitlab.backend.workout.util.BookingTimes.BookingTime;

class BookingTimesTest {

	private static void rejects(String start, Integer duration, String field, String code) {
		assertThatThrownBy(() -> BookingTimes.parse(start, duration)).isInstanceOfSatisfying(
				FieldValidationException.class,
				e -> assertThat(e.errors()).containsExactly(new FieldViolation(field, code)));
	}

	@Test
	void neitherMeansNoTime() {
		assertThat(BookingTimes.parse(null, null)).isEmpty();
	}

	@Test
	void validPair() {
		assertThat(BookingTimes.parse("18:00", 60)).contains(new BookingTime(LocalTime.of(18, 0), 60));
	}

	@Test
	void missingDurationIsRequired() {
		rejects("18:00", null, "durationMinutes", "REQUIRED");
	}

	@Test
	void missingStartIsRequired() {
		rejects(null, 60, "startTime", "REQUIRED");
	}

	@Test
	void badFormatIsInvalid() {
		for (String bad : new String[] { "25:00", "9:5", "18:00:00", "ab:cd" }) {
			rejects(bad, 60, "startTime", "INVALID");
		}
	}

	@Test
	void durationOutOfRange() {
		rejects("10:00", 4, "durationMinutes", "OUT_OF_RANGE");
		rejects("10:00", 601, "durationMinutes", "OUT_OF_RANGE");
	}

	@Test
	void pastMidnightIsOutOfRange() {
		rejects("23:30", 60, "durationMinutes", "OUT_OF_RANGE");
	}

	@Test
	void endsExactlyAtMidnight() {
		assertThat(BookingTimes.parse("23:00", 60)).contains(new BookingTime(LocalTime.of(23, 0), 60));
		assertThat(BookingTimes.parse("00:00", 5)).isPresent();
	}

	@Test
	void reportsEveryViolation() {
		assertThatThrownBy(() -> BookingTimes.parse("xx", 3)).isInstanceOfSatisfying(FieldValidationException.class,
				e -> assertThat(e.errors()).containsExactly(new FieldViolation("startTime", "INVALID"),
						new FieldViolation("durationMinutes", "OUT_OF_RANGE")));
	}

	@Test
	void formatPadsHoursAndMinutes() {
		assertThat(BookingTimes.format(LocalTime.of(7, 5))).isEqualTo("07:05");
	}

}
