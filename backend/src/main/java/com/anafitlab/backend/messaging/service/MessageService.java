package com.anafitlab.backend.messaging.service;

import java.time.Clock;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.UUID;

import org.springframework.context.ApplicationEventPublisher;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.client.entity.CoachClient;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.ratelimit.RateLimitProperties;
import com.anafitlab.backend.common.ratelimit.RateLimiter;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.common.validation.TrimmedText;
import com.anafitlab.backend.messaging.dto.MessagePageResponse;
import com.anafitlab.backend.messaging.dto.MessageResponse;
import com.anafitlab.backend.messaging.dto.SendMessageRequest;
import com.anafitlab.backend.messaging.entity.Message;
import com.anafitlab.backend.messaging.repository.ConversationQueries;
import com.anafitlab.backend.messaging.repository.MessageRepository;

/** Sending (ACTIVE or PAUSED only, rate limited) and the history (any status). Messages are never edited. */
@Service
public class MessageService {

	static final String RATE_LIMIT_BUCKET = "chat-send";

	private final ConversationService conversations;
	private final MessageRepository messages;
	private final ConversationQueries queries;
	private final RateLimiter rateLimiter;
	private final RateLimitProperties limits;
	private final ApplicationEventPublisher events;
	private final Clock clock;

	MessageService(ConversationService conversations, MessageRepository messages, ConversationQueries queries,
			RateLimiter rateLimiter, RateLimitProperties limits, ApplicationEventPublisher events, Clock clock) {
		this.conversations = conversations;
		this.messages = messages;
		this.queries = queries;
		this.rateLimiter = rateLimiter;
		this.limits = limits;
		this.events = events;
		this.clock = clock;
	}

	/** Stores the message and publishes {@link MessageSent} inside the transaction (pushed after commit). */
	@Transactional
	public MessageResponse send(UUID conversationId, CurrentUser me, SendMessageRequest request) {
		CoachClient link = conversations.requireMember(conversationId, me);
		if (link.getStatus() == RelationshipStatus.ENDED) {
			throw new ApiException(HttpStatus.CONFLICT, "CONVERSATION_ENDED");
		}
		String body = TrimmedText.required(request.body(), "body");
		rateLimiter.hit(RATE_LIMIT_BUCKET, me.id().toString(), limits.chatSend().limit());
		// Truncated to the column's precision so the value returned and pushed equals the stored one.
		Instant sentAt = clock.instant().truncatedTo(ChronoUnit.MICROS);
		Message message = messages.saveAndFlush(new Message(link.getId(), me.id(), body, sentAt));
		events.publishEvent(new MessageSent(link.getId(), link.getCoachId(), link.getClientId(), message));
		return MessageResponse.from(message, me.id());
	}

	/** Newest first by (sentAt, id); with {@code before}, only messages strictly older than that one. */
	@Transactional(readOnly = true)
	public MessagePageResponse history(UUID conversationId, CurrentUser me, UUID before, int size) {
		CoachClient link = conversations.requireMember(conversationId, me);
		Instant beforeSentAt = null;
		if (before != null) {
			beforeSentAt = messages.findByIdAndCoachClientId(before, link.getId())
				.orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "MESSAGE_NOT_FOUND"))
				.getSentAt();
		}
		List<Message> found = queries.page(link.getId(), beforeSentAt, before, size + 1);
		boolean hasMore = found.size() > size;
		List<MessageResponse> items = found.stream().limit(size).map(m -> MessageResponse.from(m, me.id())).toList();
		return new MessagePageResponse(items, hasMore);
	}

}
