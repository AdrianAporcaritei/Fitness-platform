package com.anafitlab.backend.messaging.service;

import java.util.UUID;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.stereotype.Component;
import org.springframework.transaction.event.TransactionPhase;
import org.springframework.transaction.event.TransactionalEventListener;

import com.anafitlab.backend.auth.service.AccountDeleted;
import com.anafitlab.backend.messaging.dto.ChatEventPayload;
import com.anafitlab.backend.messaging.dto.MessageResponse;

/**
 * Pushes chat events to the users of a relationship after the transaction commits (nothing on rollback).
 * A failed push is logged and swallowed: the data is committed and the REST call must still succeed.
 */
@Component
class ChatEvents {

	static final String QUEUE = "/queue/chat";

	private static final Logger log = LoggerFactory.getLogger(ChatEvents.class);

	private final SimpMessagingTemplate messaging;

	ChatEvents(SimpMessagingTemplate messaging) {
		this.messaging = messaging;
	}

	@TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)
	void onMessageSent(MessageSent event) {
		for (UUID recipient : new UUID[] {event.coachId(), event.clientId()}) {
			push(recipient, new ChatEventPayload.MessageEvent(event.conversationId(),
					MessageResponse.from(event.message(), recipient)));
		}
	}

	@TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)
	void onMessagesRead(MessagesRead event) {
		push(event.otherId(), new ChatEventPayload.ReadEvent(event.conversationId(), event.readAt()));
	}

	@TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)
	void onAccountDeleted(AccountDeleted event) {
		if (event.coachId() != null) {
			push(event.coachId(), new ChatEventPayload.ConversationDeletedEvent(event.conversationId()));
		}
	}

	private void push(UUID userId, ChatEventPayload payload) {
		try {
			messaging.convertAndSendToUser(userId.toString(), QUEUE, payload);
		}
		catch (RuntimeException ex) {
			log.warn("Could not push {} event for conversation {}", payload.type(), payload.conversationId(), ex);
		}
	}

}
