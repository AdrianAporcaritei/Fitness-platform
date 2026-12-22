package com.anafitlab.backend.notification.service;

import java.time.Clock;
import java.time.LocalDate;
import java.util.UUID;

import org.springframework.context.ApplicationEventPublisher;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.notification.dto.NotificationPageResponse;
import com.anafitlab.backend.notification.dto.NotificationPayload;
import com.anafitlab.backend.notification.dto.NotificationType;
import com.anafitlab.backend.notification.dto.UnreadNotificationCountResponse;
import com.anafitlab.backend.notification.repository.NotificationQueries;

/**
 * Writes and reads notifications. {@code notify} and {@code notifyGrouped} join the caller's transaction, so a rolled
 * back action notifies nobody, and write nothing when the recipient is the actor. The other methods act on the current
 * user's own rows.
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

	@Transactional(readOnly = true)
	public NotificationPageResponse list(CurrentUser current, int page, int size) {
		long total = queries.count(current.id());
		return new NotificationPageResponse(queries.findPage(current.id(), size, (long) page * size), page, size, total,
				(int) ((total + size - 1) / size));
	}

	@Transactional(readOnly = true)
	public UnreadNotificationCountResponse unreadCount(CurrentUser current) {
		return new UnreadNotificationCountResponse(queries.unreadCount(current.id()));
	}

	/** Idempotent: a read row keeps its read time. */
	@Transactional
	public void markRead(CurrentUser current, UUID id) {
		if (queries.markRead(current.id(), id, clock.instant()) > 0) {
			events.publishEvent(new NotificationsRead(current.id()));
		}
		else if (!queries.exists(current.id(), id)) {
			throw new ApiException(HttpStatus.NOT_FOUND, "NOTIFICATION_NOT_FOUND");
		}
	}

	@Transactional
	public void markAllRead(CurrentUser current) {
		if (queries.markAllRead(current.id(), clock.instant()) > 0) {
			events.publishEvent(new NotificationsRead(current.id()));
		}
	}

	public static String groupKey(NotificationType type, UUID clientId, LocalDate day) {
		return type.name() + ":" + clientId + ":" + day;
	}

	private void publish(UUID userId, UUID notificationId) {
		events.publishEvent(new NotificationCreated(userId, notificationId));
	}

}
