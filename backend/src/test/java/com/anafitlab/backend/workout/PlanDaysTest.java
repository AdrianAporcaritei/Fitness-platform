package com.anafitlab.backend.workout;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.time.LocalDate;

import org.junit.jupiter.api.Test;

import com.anafitlab.backend.workout.util.PlanDays;

class PlanDaysTest {

	@Test
	void weekAndWeekday() {
		assertEquals(1, PlanDays.week(0));
		assertEquals(1, PlanDays.week(6));
		assertEquals(2, PlanDays.week(7));
		assertEquals(2, PlanDays.weekday(9));
		assertEquals(0, PlanDays.weekday(14));
		assertEquals(14, PlanDays.firstDay(3));
	}

	@Test
	void range() {
		assertTrue(PlanDays.inRange(13, 2));
		assertFalse(PlanDays.inRange(14, 2));
		assertFalse(PlanDays.inRange(-1, 2));
		assertEquals(5, PlanDays.MAX_PER_DAY);
	}

	@Test
	void datesFromStart() {
		LocalDate start = LocalDate.of(2026, 11, 16);
		assertEquals(LocalDate.of(2026, 11, 25), PlanDays.dateOf(start, 9));
		assertEquals(LocalDate.of(2027, 1, 10), PlanDays.endDate(start, 8));
		assertEquals(55, PlanDays.dayIndexOf(start, LocalDate.of(2027, 1, 10)));
	}

}
