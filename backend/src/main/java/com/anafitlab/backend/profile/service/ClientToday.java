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
		return clock.instant().atZone(zone(clientId)).toLocalDate();
	}

	private ZoneId zone(UUID clientId) {
		String timezone = users.findById(clientId).map(AppUser::getTimezone).orElse(null);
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
