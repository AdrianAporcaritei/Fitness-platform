package com.anafitlab.backend.notification.service;

import java.time.Clock;
import java.time.LocalDate;
import java.util.UUID;

import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.notification.dto.NotificationPayload;
import com.anafitlab.backend.notification.dto.NotificationType;
import com.anafitlab.backend.notification.repository.NotificationQueries;

/**
 * Writes notifications. Both methods join the caller's transaction, so a rolled back action notifies nobody, and
 * write nothing when the recipient is the actor.
 */
@Service
public class NotificationService {

	private final NotificationQueries queries;

	private final ApplicationEventPublisher events;

	private final Clock clock;

	NotificationService(NotificationQueries queries, ApplicationEventPublisher events, Clock clock) {
		this.queries = queries;
		this.events = events;
		this.clock = clock;
	}

	@Transactional(propagation = Propagation.MANDATORY)
	public void notify(UUID actorId, UUID recipientId, NotificationType type, NotificationPayload payload) {
		if (recipientId.equals(actorId)) {
			return;
		}
		publish(recipientId, queries.insert(recipientId, actorId, type, payload, clock.instant()));
	}

	/** One row per recipient and group key; see {@link #groupKey}. */
	@Transactional(propagation = Propagation.MANDATORY)
	public void notifyGrouped(UUID actorId, UUID recipientId, NotificationType type, NotificationPayload payload,
			String groupKey) {
		if (recipientId.equals(actorId)) {
			return;
		}
		publish(recipientId, queries.upsertGrouped(recipientId, actorId, type, payload, groupKey, clock.instant()));
	}

	public static String groupKey(NotificationType type, UUID clientId, LocalDate day) {
		return type.name() + ":" + clientId + ":" + day;
	}

	private void publish(UUID userId, UUID notificationId) {
		events.publishEvent(new NotificationCreated(userId, notificationId));
	}

}
