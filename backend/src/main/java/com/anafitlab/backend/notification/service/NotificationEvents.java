package com.anafitlab.backend.notification.service;

import java.util.UUID;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.stereotype.Component;
import org.springframework.transaction.event.TransactionPhase;
import org.springframework.transaction.event.TransactionalEventListener;

import com.anafitlab.backend.notification.dto.NotificationEventPayload;
import com.anafitlab.backend.notification.repository.NotificationQueries;

/**
 * Pushes notification events to their recipient after the transaction commits (nothing on rollback).
 * A failed push is logged and swallowed: the data is committed and the REST call must still succeed.
 */
@Component
class NotificationEvents {

	static final String QUEUE = "/queue/notifications";

	private static final Logger log = LoggerFactory.getLogger(NotificationEvents.class);

	private final NotificationQueries queries;

	private final SimpMessagingTemplate messaging;

	NotificationEvents(NotificationQueries queries, SimpMessagingTemplate messaging) {
		this.queries = queries;
		this.messaging = messaging;
	}

	/** Sends nothing if the row is already gone. */
	@TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)
	void onCreated(NotificationCreated event) {
		push(event.userId(), () -> queries.findForUser(event.userId(), event.notificationId())
			.ifPresent(row -> send(event.userId(),
					new NotificationEventPayload.Created(row, queries.unreadCount(event.userId())))));
	}

	@TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)
	void onRead(NotificationsRead event) {
		push(event.userId(),
				() -> send(event.userId(), new NotificationEventPayload.Read(queries.unreadCount(event.userId()))));
	}

	private void send(UUID userId, NotificationEventPayload payload) {
		messaging.convertAndSendToUser(userId.toString(), QUEUE, payload);
	}

	private void push(UUID userId, Runnable action) {
		try {
			action.run();
		}
		catch (RuntimeException ex) {
			log.warn("Could not push a notification event to user {}", userId, ex);
		}
	}

}
