package com.anafitlab.backend.notification.service;

import java.time.Clock;
import java.time.Duration;

import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

import com.anafitlab.backend.notification.repository.NotificationQueries;

/** Notifications are kept for 90 days, read or not. */
@Component
public class NotificationCleanup {

	private static final Duration RETENTION = Duration.ofDays(90);

	private final NotificationQueries queries;

	private final Clock clock;

	NotificationCleanup(NotificationQueries queries, Clock clock) {
		this.queries = queries;
		this.clock = clock;
	}

	@Scheduled(cron = "0 30 3 * * *", zone = "UTC")
	public void run() {
		queries.deleteCreatedBefore(clock.instant().minus(RETENTION));
	}

}
