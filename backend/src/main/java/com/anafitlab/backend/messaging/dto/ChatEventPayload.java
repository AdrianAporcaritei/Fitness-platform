package com.anafitlab.backend.messaging.dto;

import java.time.Instant;
import java.util.UUID;

/** A live event pushed on {@code /user/queue/chat}; {@code type} tells the app which shape it is. */
public sealed interface ChatEventPayload {

	String type();

	UUID conversationId();

	/** A new message, sent to both people; {@code message.mine} is computed for the recipient. */
	record MessageEvent(String type, UUID conversationId, MessageResponse message) implements ChatEventPayload {

		public MessageEvent(UUID conversationId, MessageResponse message) {
			this("MESSAGE", conversationId, message);
		}

	}

	/** The recipient's messages in the conversation were read at {@code readAt}. */
	record ReadEvent(String type, UUID conversationId, Instant readAt) implements ChatEventPayload {

		public ReadEvent(UUID conversationId, Instant readAt) {
			this("READ", conversationId, readAt);
		}

	}

	/** The conversation no longer exists because the client deleted their account; sent to the coach. */
	record ConversationDeletedEvent(String type, UUID conversationId) implements ChatEventPayload {

		public ConversationDeletedEvent(UUID conversationId) {
			this("CONVERSATION_DELETED", conversationId);
		}

	}

}
