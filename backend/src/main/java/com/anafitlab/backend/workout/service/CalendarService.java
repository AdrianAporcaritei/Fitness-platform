package com.anafitlab.backend.workout.service;

import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.UUID;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.common.error.FieldValidationException;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.workout.dto.CalendarEntry;
import com.anafitlab.backend.workout.repository.CalendarQuery;

@Service
public class CalendarService {

	/** The longest range, counting both ends. */
	static final int MAX_DAYS = 42;

	private final CalendarQuery query;

	CalendarService(CalendarQuery query) {
		this.query = query;
	}

	@Transactional(readOnly = true)
	public List<CalendarEntry> list(CurrentUser coach, LocalDate from, LocalDate to, UUID clientId) {
		if (to.isBefore(from) || ChronoUnit.DAYS.between(from, to) >= MAX_DAYS) {
			throw FieldValidationException.of("to", "OUT_OF_RANGE");
		}
		return query.find(coach.id(), from, to, clientId);
	}

}
