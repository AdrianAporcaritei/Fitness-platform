package com.anafitlab.backend.workout.service;

import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.common.error.FieldValidationException;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.profile.service.ClientToday;
import com.anafitlab.backend.workout.dto.CalendarEntry;
import com.anafitlab.backend.workout.repository.CalendarQuery;

@Service
public class CalendarService {

	/** The longest range, counting both ends. */
	static final int MAX_DAYS = 42;

	private final CalendarQuery query;

	private final ClientToday clientToday;

	CalendarService(CalendarQuery query, ClientToday clientToday) {
		this.query = query;
		this.clientToday = clientToday;
	}

	@Transactional(readOnly = true)
	public List<CalendarEntry> list(CurrentUser coach, LocalDate from, LocalDate to, UUID clientId) {
		if (to.isBefore(from) || ChronoUnit.DAYS.between(from, to) >= MAX_DAYS) {
			throw FieldValidationException.of("to", "OUT_OF_RANGE");
		}
		Map<UUID, LocalDate> todays = new HashMap<>();
		return query.find(coach.id(), from, to, clientId).stream().map(e -> {
			LocalDate today = todays.computeIfAbsent(e.clientId(), clientToday::of);
			return new CalendarEntry(e.id(), e.date(), e.workoutName(), e.clientId(), e.clientFirstName(),
					e.clientLastName(), e.status(), e.relationshipStatus(), e.startTime(), e.durationMinutes(),
					e.planId(), e.planName(), e.dayIndex(), WorkoutTransitions.missed(e.status(), e.date(), today),
					e.rating());
		}).toList();
	}

}
