package com.anafitlab.backend.messaging.service;

import java.time.Clock;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import org.springframework.context.ApplicationEventPublisher;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.client.entity.CoachClient;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.client.repository.CoachClientRepository;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.messaging.dto.ConversationResponse;
import com.anafitlab.backend.messaging.dto.MessagePreviewResponse;
import com.anafitlab.backend.messaging.dto.UnreadMessageCountResponse;
import com.anafitlab.backend.messaging.repository.ConversationQueries;
import com.anafitlab.backend.messaging.repository.MessageRepository;
import com.anafitlab.backend.profile.dto.AuthorResponse;
import com.anafitlab.backend.profile.service.AuthorLookup;

/**
 * Conversations are coach_client rows. Only the two people in the relationship can see one, in every status (ENDED
 * included, spec decision 2); everyone else gets 404. Chat does not use ClientAccessPolicy.
 */
@Service
public class ConversationService {

	private final CoachClientRepository relationships;
	private final ConversationQueries queries;
	private final MessageRepository messages;
	private final AuthorLookup authors;
	private final ApplicationEventPublisher events;
	private final Clock clock;

	ConversationService(CoachClientRepository relationships, ConversationQueries queries, MessageRepository messages,
			AuthorLookup authors, ApplicationEventPublisher events, Clock clock) {
		this.relationships = relationships;
		this.queries = queries;
		this.messages = messages;
		this.authors = authors;
		this.events = events;
		this.clock = clock;
	}

	/** The relationship when the caller is its coach or client (any status); otherwise 404. */
	public CoachClient requireMember(UUID conversationId, CurrentUser me) {
		return relationships.findById(conversationId)
			.filter(link -> me.id().equals(link.getCoachId()) || me.id().equals(link.getClientId()))
			.orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "CONVERSATION_NOT_FOUND"));
	}

	/**
	 * Coach: not ended before ended; within each, latest message first, then those without messages by the client's
	 * name, then id. Client: the current relationship first, then past ones by latest message.
	 */
	@Transactional(readOnly = true)
	public List<ConversationResponse> list(CurrentUser me) {
		List<ConversationRow> rows = queries.forUser(me.id());
		Map<UUID, AuthorResponse> others = authors.byIds(rows.stream().map(row -> other(row, me.id())).toList());
		List<ConversationRow> ordered = new ArrayList<>(rows);
		// Rows arrive ordered by latest message DESC NULLS LAST, then id; the sorts below are stable.
		if (me.role() == Role.COACH) {
			// Rows with messages keep the query's order; rows without are ordered by name.
			Comparator<ConversationRow> withoutMessagesByName = (a, b) -> a.lastSentAt() != null ? 0
					: byName(others.get(other(a, me.id())), others.get(other(b, me.id())), a.id(), b.id());
			ordered.sort(Comparator.comparing((ConversationRow row) -> row.status() == RelationshipStatus.ENDED)
				.thenComparing(row -> row.lastSentAt() == null)
				.thenComparing(withoutMessagesByName));
		}
		else {
			ordered.sort(Comparator.comparing((ConversationRow row) -> row.status() == RelationshipStatus.ENDED));
		}
		return ordered.stream().map(row -> respond(row, others.get(other(row, me.id())), me.id())).toList();
	}

	@Transactional(readOnly = true)
	public UnreadMessageCountResponse unreadCount(CurrentUser me) {
		return new UnreadMessageCountResponse(Math.toIntExact(messages.countUnreadFor(me.id())));
	}

	/** Marks the other person's unread messages read; publishes {@link MessagesRead} when any row changed. */
	@Transactional
	public void markRead(UUID conversationId, CurrentUser me) {
		CoachClient link = requireMember(conversationId, me);
		UUID otherId = me.id().equals(link.getCoachId()) ? link.getClientId() : link.getCoachId();
		Instant readAt = clock.instant().truncatedTo(ChronoUnit.MICROS);
		if (messages.markRead(link.getId(), me.id(), readAt) > 0) {
			events.publishEvent(new MessagesRead(link.getId(), me.id(), otherId, readAt));
		}
	}

	private static UUID other(ConversationRow row, UUID me) {
		return me.equals(row.coachId()) ? row.clientId() : row.coachId();
	}

	/** First name, then last name (case-insensitive), then id in Postgres byte order (UUID text order). */
	private static int byName(AuthorResponse a, AuthorResponse b, UUID aId, UUID bId) {
		int c = Comparator.nullsLast(Comparator.comparing(AuthorResponse::firstName, String.CASE_INSENSITIVE_ORDER)
			.thenComparing(AuthorResponse::lastName, String.CASE_INSENSITIVE_ORDER)).compare(a, b);
		return c != 0 ? c : aId.toString().compareTo(bId.toString());
	}

	private static ConversationResponse respond(ConversationRow row, AuthorResponse other, UUID me) {
		MessagePreviewResponse last = row.lastSentAt() == null ? null
				: new MessagePreviewResponse(row.lastBody(), row.lastSentAt(), me.equals(row.lastSenderId()));
		return new ConversationResponse(row.id(), row.clientId(), other, row.status(), row.startedAt(), row.endedAt(),
				last, Math.toIntExact(row.unreadCount()), row.status() != RelationshipStatus.ENDED);
	}

}
