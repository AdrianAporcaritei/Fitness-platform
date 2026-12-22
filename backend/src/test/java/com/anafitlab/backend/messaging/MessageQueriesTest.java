package com.anafitlab.backend.messaging;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.jdbc.core.JdbcTemplate;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.client.entity.CoachClient;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.messaging.entity.Message;
import com.anafitlab.backend.messaging.repository.ConversationQueries;
import com.anafitlab.backend.messaging.repository.MessageRepository;
import com.anafitlab.backend.messaging.service.ConversationRow;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.TestFixtures;

class MessageQueriesTest extends IntegrationTestBase {

	private static final Instant T0 = Instant.parse("2026-12-01T10:00:00Z");

	@Autowired
	private TestFixtures fixtures;

	@Autowired
	private MessageRepository messages;

	@Autowired
	private ConversationQueries queries;

	@Autowired
	private JdbcTemplate jdbc;

	private AppUser coach() {
		return fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach@example.com");
	}

	private AppUser client(String email) {
		return fixtures.user(Role.CLIENT, UserStatus.ACTIVE, email);
	}

	private Message send(CoachClient link, AppUser sender, String body, Instant at) {
		return messages.saveAndFlush(new Message(link.getId(), sender.getId(), body, at));
	}

	private void insertRaw(CoachClient link, AppUser sender, String body) {
		jdbc.update("INSERT INTO message (coach_client_id, sender_id, body) VALUES (?, ?, ?)", link.getId(),
				sender.getId(), body);
	}

	@Test
	void bodyCheckRejectsEmptyAndTooLong() {
		AppUser coach = coach();
		AppUser client = client("c1@example.com");
		CoachClient link = fixtures.link(coach, client, RelationshipStatus.ACTIVE);

		assertThatThrownBy(() -> insertRaw(link, coach, "")).isInstanceOf(DataIntegrityViolationException.class);
		assertThatThrownBy(() -> insertRaw(link, coach, "a".repeat(2001)))
				.isInstanceOf(DataIntegrityViolationException.class);
		insertRaw(link, coach, "a".repeat(2000));
		assertThat(jdbc.queryForObject("SELECT count(*) FROM message", Long.class)).isEqualTo(1);
	}

	@Test
	void pageOrdersBySentAtThenId() {
		AppUser coach = coach();
		AppUser client = client("c1@example.com");
		CoachClient link = fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		send(link, coach, "one", T0);
		send(link, client, "two", T0.plusSeconds(60));
		send(link, coach, "three", T0.plusSeconds(60));

		List<Message> first = queries.page(link.getId(), null, null, 2);
		assertThat(first).hasSize(2);
		assertThat(first).extracting(Message::getSentAt).containsExactly(T0.plusSeconds(60), T0.plusSeconds(60));
		// Postgres orders uuids bytewise, which matches comparing the lowercase hex strings (not UUID.compareTo)
		assertThat(first.get(0).getId().toString().compareTo(first.get(1).getId().toString())).isGreaterThan(0);

		Message last = first.get(1);
		List<Message> second = queries.page(link.getId(), last.getSentAt(), last.getId(), 2);
		assertThat(second).extracting(Message::getBody).containsExactly("one");
	}

	@Test
	void forUserListsActivePausedAndEndedWithMessages() {
		AppUser coach = coach();
		AppUser active = client("a@example.com");
		AppUser paused = client("p@example.com");
		AppUser endedWith = client("e1@example.com");
		AppUser endedWithout = client("e2@example.com");
		CoachClient activeLink = fixtures.link(coach, active, RelationshipStatus.ACTIVE);
		CoachClient pausedLink = fixtures.link(coach, paused, RelationshipStatus.PAUSED);
		CoachClient endedLink = fixtures.link(coach, endedWith, RelationshipStatus.ENDED);
		fixtures.link(coach, endedWithout, RelationshipStatus.ENDED);

		send(activeLink, active, "hi coach", T0);
		send(activeLink, active, "are you there", T0.plusSeconds(10));
		send(activeLink, coach, "yes", T0.plusSeconds(20));
		send(endedLink, endedWith, "bye", T0.plusSeconds(5));

		List<ConversationRow> rows = queries.forUser(coach.getId());
		assertThat(rows).extracting(ConversationRow::id)
				.containsExactlyInAnyOrder(activeLink.getId(), pausedLink.getId(), endedLink.getId());

		ConversationRow a = rows.stream().filter(r -> r.id().equals(activeLink.getId())).findFirst().orElseThrow();
		assertThat(a.lastBody()).isEqualTo("yes");
		assertThat(a.lastSentAt()).isEqualTo(T0.plusSeconds(20));
		assertThat(a.lastSenderId()).isEqualTo(coach.getId());
		assertThat(a.unreadCount()).isEqualTo(2);
		assertThat(a.coachId()).isEqualTo(coach.getId());
		assertThat(a.clientId()).isEqualTo(active.getId());
		assertThat(a.status()).isEqualTo(RelationshipStatus.ACTIVE);

		ConversationRow p = rows.stream().filter(r -> r.id().equals(pausedLink.getId())).findFirst().orElseThrow();
		assertThat(p.lastBody()).isNull();
		assertThat(p.lastSentAt()).isNull();
		assertThat(p.unreadCount()).isZero();

		// the client sees their own unread = the coach's message
		ConversationRow forClient = queries.forUser(active.getId()).get(0);
		assertThat(forClient.unreadCount()).isEqualTo(1);
	}

	@Test
	void markReadOnlyOthersMessages() {
		AppUser coach = coach();
		AppUser client = client("c1@example.com");
		CoachClient link = fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		Message fromClient1 = send(link, client, "a", T0);
		Message fromClient2 = send(link, client, "b", T0.plusSeconds(1));
		Message fromCoach = send(link, coach, "c", T0.plusSeconds(2));

		Instant at = T0.plusSeconds(100);
		assertThat(messages.markRead(link.getId(), coach.getId(), at)).isEqualTo(2);
		assertThat(messages.markRead(link.getId(), coach.getId(), at.plusSeconds(1))).isZero();

		assertThat(readAt(fromClient1)).isEqualTo(at);
		assertThat(readAt(fromClient2)).isEqualTo(at);
		assertThat(readAt(fromCoach)).isNull();
	}

	private Instant readAt(Message m) {
		return messages.findById(m.getId()).orElseThrow().getReadAt();
	}

	@Test
	void countUnreadAcrossConversations() {
		AppUser coach = coach();
		AppUser c1 = client("c1@example.com");
		AppUser c2 = client("c2@example.com");
		CoachClient l1 = fixtures.link(coach, c1, RelationshipStatus.ACTIVE);
		CoachClient l2 = fixtures.link(coach, c2, RelationshipStatus.ENDED);
		send(l1, c1, "a", T0);
		send(l1, c1, "b", T0.plusSeconds(1));
		send(l1, coach, "mine", T0.plusSeconds(2));
		send(l2, c2, "c", T0.plusSeconds(3));

		assertThat(messages.countUnreadFor(coach.getId())).isEqualTo(3);
		assertThat(messages.countUnreadFor(c1.getId())).isEqualTo(1);
		assertThat(messages.countUnreadFor(c2.getId())).isZero();
		assertThat(messages.countUnreadFor(UUID.randomUUID())).isZero();
	}

	@Test
	void deletingClientRemovesMessages() {
		AppUser coach = coach();
		AppUser client = client("c1@example.com");
		CoachClient link = fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		send(link, client, "a", T0);
		send(link, coach, "b", T0.plusSeconds(1));

		fixtures.delete(client);

		assertThat(jdbc.queryForObject("SELECT count(*) FROM message", Long.class)).isZero();
	}

}
