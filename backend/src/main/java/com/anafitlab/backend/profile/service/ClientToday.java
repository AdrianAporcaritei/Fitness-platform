package com.anafitlab.backend.profile.service;

import java.time.Clock;
import java.time.DateTimeException;
import java.time.LocalDate;
import java.time.ZoneId;
import java.time.ZoneOffset;
import java.util.UUID;

import org.springframework.stereotype.Component;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.repository.AppUserRepository;

/** Today's date in the client's own timezone ({@code app_user.timezone}); UTC when unknown. */
@Component
public class ClientToday {

	private final AppUserRepository users;
	private final Clock clock;

	ClientToday(AppUserRepository users, Clock clock) {
		this.users = users;
		this.clock = clock;
	}

	public LocalDate of(UUID clientId) {
		return ofZone(users.findById(clientId).map(AppUser::getTimezone).orElse(null));
	}

	/** Today in the given time zone name; UTC when null or not a valid zone. */
	public LocalDate ofZone(String timezone) {
		return clock.instant().atZone(zone(timezone)).toLocalDate();
	}

	/** The client's time zone; UTC when the client is unknown or the zone invalid. */
	public ZoneId zoneOf(UUID clientId) {
		return zone(users.findById(clientId).map(AppUser::getTimezone).orElse(null));
	}

	private static ZoneId zone(String timezone) {
		if (timezone == null) {
			return ZoneOffset.UTC;
		}
		try {
			return ZoneId.of(timezone);
		}
		catch (DateTimeException e) {
			return ZoneOffset.UTC;
		}
	}

}
