package com.anafitlab.backend.nutrition.service;

import java.time.LocalDate;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;

import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.profile.service.ClientToday;

/** The days a client may still log: from seven days ago up to the client's today. */
@Component
public class DiaryWindow {

	/** How many days back a diary day stays open. */
	public static final int DAYS_BACK = 7;

	private final ClientToday clientToday;

	DiaryWindow(ClientToday clientToday) {
		this.clientToday = clientToday;
	}

	/** The client's today, in their own timezone. */
	public LocalDate today(UUID clientId) {
		return clientToday.of(clientId);
	}

	public static boolean loggable(LocalDate today, LocalDate date) {
		return !date.isAfter(today) && !date.isBefore(today.minusDays(DAYS_BACK));
	}

	/** @throws ApiException 409 {@code DAY_NOT_LOGGABLE} when the date is outside the window */
	public void requireLoggable(UUID clientId, LocalDate date) {
		if (!loggable(today(clientId), date)) {
			throw new ApiException(HttpStatus.CONFLICT, "DAY_NOT_LOGGABLE");
		}
	}

}
