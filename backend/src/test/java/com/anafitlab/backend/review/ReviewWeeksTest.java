package com.anafitlab.backend.review;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.ZoneOffset;

import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;

import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.review.service.ReviewWeeks;

class ReviewWeeksTest {

	private static final LocalDate MONDAY = LocalDate.of(2026, 12, 14);

	@Test
	void mondayOfEveryWeekday() {
		for (int i = 0; i < 7; i++) {
			assertThat(ReviewWeeks.monday(MONDAY.plusDays(i))).isEqualTo(MONDAY);
		}
	}

	@Test
	void firstWeekIsTheStartWeek() {
		Instant wed = Instant.parse("2026-12-09T10:00:00Z");
		assertThat(ReviewWeeks.firstWeekStart(wed, ZoneOffset.UTC)).isEqualTo(LocalDate.of(2026, 12, 7));
		assertThat(ReviewWeeks.firstWeekStart(wed, ZoneId.of("Pacific/Auckland"))).isEqualTo(LocalDate.of(2026, 12, 7));
		assertThat(ReviewWeeks.firstWeekStart(Instant.parse("2026-12-13T23:30:00Z"), ZoneId.of("Pacific/Auckland")))
			.isEqualTo(MONDAY);
	}

	@Test
	void checkOrder() {
		LocalDate current = MONDAY;
		LocalDate first = MONDAY.minusWeeks(2);
		assertCode(MONDAY.plusDays(8), current, first, "WEEK_NOT_MONDAY");
		assertCode(MONDAY.plusWeeks(1), current, first, "WEEK_IN_FUTURE");
		assertCode(first.minusWeeks(1), current, first, "WEEK_BEFORE_RELATIONSHIP");
		assertThatCode(() -> ReviewWeeks.check(current, current, first)).doesNotThrowAnyException();
		assertThatCode(() -> ReviewWeeks.check(first, current, first)).doesNotThrowAnyException();
	}

	private static void assertCode(LocalDate week, LocalDate current, LocalDate first, String code) {
		assertThatThrownBy(() -> ReviewWeeks.check(week, current, first)).isInstanceOfSatisfying(ApiException.class,
				e -> {
					assertThat(e.status()).isEqualTo(HttpStatus.BAD_REQUEST);
					assertThat(e.code()).isEqualTo(code);
				});
	}

}
