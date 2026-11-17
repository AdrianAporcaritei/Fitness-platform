package com.anafitlab.backend.nutrition.service;

import java.time.Clock;
import java.time.LocalDate;
import java.time.ZoneId;

import org.springframework.stereotype.Component;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.nutrition.entity.MealPlan;

/** Calendar dates of client meal plans, seen from the client's timezone. */
@Component
public class ClientDates {

	private final Clock clock;

	ClientDates(Clock clock) {
		this.clock = clock;
	}

	/** The client's current date in their own timezone. */
	public LocalDate today(AppUser client) {
		return clock.instant().atZone(ZoneId.of(client.getTimezone())).toLocalDate();
	}

	/** The last day of a client plan: start + length - 1. */
	public static LocalDate endDate(MealPlan plan) {
		return plan.getStartDate().plusDays(plan.getLengthDays() - 1L);
	}

}
