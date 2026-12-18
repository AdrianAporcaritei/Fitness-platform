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
import com.anafitlab.backend.review.service.ReviewDays;

class ReviewDaysTest {

	private static final LocalDate TODAY = LocalDate.of(2026, 12, 16);

	private static final LocalDate FIRST = LocalDate.of(2026, 12, 2);

	@Test
	void firstDayInClientZone() {
		Instant started = Instant.parse("2026-12-09T10:00:00Z");
		assertThat(ReviewDays.firstDay(started, ZoneOffset.UTC)).isEqualTo(LocalDate.of(2026, 12, 9));
		assertThat(ReviewDays.firstDay(Instant.parse("2026-12-09T11:30:00Z"), ZoneId.of("Pacific/Auckland")))
			.isEqualTo(LocalDate.of(2026, 12, 10));
	}

	@Test
	void checkOrder() {
		assertCode(LocalDate.of(2026, 12, 17), "DAY_IN_FUTURE");
		assertCode(LocalDate.of(2026, 12, 1), "DAY_BEFORE_RELATIONSHIP");
		assertThatCode(() -> ReviewDays.check(TODAY, TODAY, FIRST)).doesNotThrowAnyException();
		assertThatCode(() -> ReviewDays.check(FIRST, TODAY, FIRST)).doesNotThrowAnyException();
	}

	@Test
	void allowedMatchesCheck() {
		assertThat(ReviewDays.allowed(LocalDate.of(2026, 12, 17), TODAY, FIRST)).isFalse();
		assertThat(ReviewDays.allowed(LocalDate.of(2026, 12, 1), TODAY, FIRST)).isFalse();
		assertThat(ReviewDays.allowed(TODAY, TODAY, FIRST)).isTrue();
		assertThat(ReviewDays.allowed(FIRST, TODAY, FIRST)).isTrue();
	}

	private static void assertCode(LocalDate day, String code) {
		assertThatThrownBy(() -> ReviewDays.check(day, TODAY, FIRST)).isInstanceOfSatisfying(ApiException.class,
				e -> {
					assertThat(e.status()).isEqualTo(HttpStatus.BAD_REQUEST);
					assertThat(e.code()).isEqualTo(code);
				});
	}

}
