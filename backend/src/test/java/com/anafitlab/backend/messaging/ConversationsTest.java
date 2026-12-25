package com.anafitlab.backend.messaging;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.notNullValue;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Duration;
import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.event.ApplicationEvents;
import org.springframework.test.context.event.RecordApplicationEvents;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.client.entity.CoachClient;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.client.repository.CoachClientRepository;
import com.anafitlab.backend.messaging.service.MessageSent;
import com.anafitlab.backend.messaging.service.MessagesRead;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.MutableClock;
import com.anafitlab.backend.support.TestFixtures;
import com.jayway.jsonpath.JsonPath;

@RecordApplicationEvents
class ConversationsTest extends IntegrationTestBase {

	private static final Instant NOW = Instant.parse("2026-12-18T10:00:00.123456Z");

	@Autowired
	MockMvc mockMvc;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	CoachClientRepository links;

	@Autowired
	MutableClock testClock;

	@Autowired
	JdbcTemplate jdbc;

	@Autowired
	ApplicationEvents events;

	@BeforeEach
	void clock() {
		testClock.set(NOW);
	}

	private AppUser coach(String email) {
		return fixtures.user(Role.COACH, UserStatus.ACTIVE, email, "Coach", email);
	}

	private AppUser client(String email, String firstName) {
		return fixtures.user(Role.CLIENT, UserStatus.ACTIVE, email, firstName, "Client");
	}

	private CoachClient link(AppUser coach, AppUser client, RelationshipStatus status) {
		return fixtures.link(coach, client, status);
	}

	private void changeStatus(CoachClient link, RelationshipStatus status) {
		CoachClient fresh = links.findById(link.getId()).orElseThrow();
		fresh.setStatus(status);
		if (status == RelationshipStatus.ENDED) {
			fresh.setEndedAt(testClock.instant());
		}
		links.save(fresh);
	}

	private ResultActions send(AppUser actor, UUID conversationId, String json) throws Exception {
		return mockMvc.perform(post("/api/v1/conversations/{id}/messages", conversationId)
			.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor))
			.contentType(MediaType.APPLICATION_JSON)
			.content(json));
	}

	private ResultActions sendText(AppUser actor, UUID conversationId, String text) throws Exception {
		return send(actor, conversationId, "{\"body\":\"" + text + "\"}");
	}

	private String sendOk(AppUser actor, CoachClient link, String text) throws Exception {
		String response = sendText(actor, link.getId(), text).andExpect(status().isCreated())
			.andReturn()
			.getResponse()
			.getContentAsString();
		return JsonPath.read(response, "$.id");
	}

	private ResultActions history(AppUser actor, UUID conversationId) throws Exception {
		return mockMvc.perform(get("/api/v1/conversations/{id}/messages", conversationId)
			.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor)));
	}

	private ResultActions history(AppUser actor, UUID conversationId, String before, int size) throws Exception {
		var request = get("/api/v1/conversations/{id}/messages", conversationId)
			.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor))
			.param("size", String.valueOf(size));
		if (before != null) {
			request.param("before", before);
		}
		return mockMvc.perform(request);
	}

	private ResultActions read(AppUser actor, UUID conversationId) throws Exception {
		return mockMvc.perform(post("/api/v1/conversations/{id}/read", conversationId)
			.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor)));
	}

	private ResultActions list(AppUser actor) throws Exception {
		return mockMvc.perform(get("/api/v1/conversations").header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor)));
	}

	private ResultActions unread(AppUser actor) throws Exception {
		return mockMvc.perform(get("/api/v1/conversations/unread-count")
			.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor)));
	}

	private static void expectCode(ResultActions result, int status, String code) throws Exception {
		result.andExpect(status().is(status)).andExpect(jsonPath("$.code").value(code));
	}

	private static void expectField(ResultActions result, String field, String code) throws Exception {
		result.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("VALIDATION_FAILED"))
			.andExpect(jsonPath("$.errors[0].field").value(field))
			.andExpect(jsonPath("$.errors[0].code").value(code));
	}

	@Test
	void coachAndClientExchangeMessages() throws Exception {
		AppUser coach = coach("coach@example.com");
		AppUser client = client("client@example.com", "Ana");
		CoachClient link = link(coach, client, RelationshipStatus.ACTIVE);

		sendText(coach, link.getId(), "Hello").andExpect(status().isCreated())
			.andExpect(jsonPath("$.id").value(notNullValue()))
			.andExpect(jsonPath("$.senderId").value(coach.getId().toString()))
			.andExpect(jsonPath("$.mine").value(true))
			.andExpect(jsonPath("$.body").value("Hello"))
			.andExpect(jsonPath("$.sentAt").value("2026-12-18T10:00:00.123456Z"))
			.andExpect(jsonPath("$.readAt").value(nullValue()));
		assertThat(events.stream(MessageSent.class)).singleElement().satisfies(e -> {
			assertThat(e.conversationId()).isEqualTo(link.getId());
			assertThat(e.coachId()).isEqualTo(coach.getId());
			assertThat(e.clientId()).isEqualTo(client.getId());
			assertThat(e.message().getBody()).isEqualTo("Hello");
		});

		history(client, link.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$.items", hasSize(1)))
			.andExpect(jsonPath("$.items[0].mine").value(false))
			.andExpect(jsonPath("$.items[0].body").value("Hello"))
			.andExpect(jsonPath("$.hasMore").value(false));

		list(client).andExpect(status().isOk())
			.andExpect(jsonPath("$", hasSize(1)))
			.andExpect(jsonPath("$[0].id").value(link.getId().toString()))
			.andExpect(jsonPath("$[0].clientId").value(client.getId().toString()))
			.andExpect(jsonPath("$[0].other.id").value(coach.getId().toString()))
			.andExpect(jsonPath("$[0].other.role").value("COACH"))
			.andExpect(jsonPath("$[0].status").value("ACTIVE"))
			.andExpect(jsonPath("$[0].startedAt").value(notNullValue()))
			.andExpect(jsonPath("$[0].endedAt").value(nullValue()))
			.andExpect(jsonPath("$[0].lastMessage.body").value("Hello"))
			.andExpect(jsonPath("$[0].lastMessage.mine").value(false))
			.andExpect(jsonPath("$[0].lastMessage.sentAt").value("2026-12-18T10:00:00.123456Z"))
			.andExpect(jsonPath("$[0].unreadCount").value(1))
			.andExpect(jsonPath("$[0].canSend").value(true));
		unread(client).andExpect(status().isOk()).andExpect(jsonPath("$.count").value(1));

		testClock.advance(Duration.ofMinutes(1));
		read(client, link.getId()).andExpect(status().isNoContent());
		assertThat(events.stream(MessagesRead.class)).singleElement().satisfies(e -> {
			assertThat(e.conversationId()).isEqualTo(link.getId());
			assertThat(e.readerId()).isEqualTo(client.getId());
			assertThat(e.otherId()).isEqualTo(coach.getId());
			assertThat(e.readAt()).isEqualTo(NOW.plus(Duration.ofMinutes(1)));
		});

		history(coach, link.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$.items[0].mine").value(true))
			.andExpect(jsonPath("$.items[0].readAt").value("2026-12-18T10:01:00.123456Z"));
		unread(client).andExpect(status().isOk()).andExpect(jsonPath("$.count").value(0));
		list(client).andExpect(jsonPath("$[0].unreadCount").value(0));

		read(client, link.getId()).andExpect(status().isNoContent());
		assertThat(events.stream(MessagesRead.class)).hasSize(1);
	}

	@Test
	void pausedCanSendEndedReadsOnly() throws Exception {
		AppUser coach = coach("coach@example.com");
		AppUser client = client("client@example.com", "Ana");
		CoachClient link = link(coach, client, RelationshipStatus.PAUSED);

		sendText(coach, link.getId(), "From coach").andExpect(status().isCreated());
		sendText(client, link.getId(), "From client").andExpect(status().isCreated());
		list(coach).andExpect(jsonPath("$[0].status").value("PAUSED")).andExpect(jsonPath("$[0].canSend").value(true));

		changeStatus(link, RelationshipStatus.ENDED);

		history(coach, link.getId()).andExpect(status().isOk()).andExpect(jsonPath("$.items", hasSize(2)));
		history(client, link.getId()).andExpect(status().isOk()).andExpect(jsonPath("$.items", hasSize(2)));
		expectCode(sendText(coach, link.getId(), "Again"), 409, "CONVERSATION_ENDED");
		expectCode(sendText(client, link.getId(), "Again"), 409, "CONVERSATION_ENDED");
		read(coach, link.getId()).andExpect(status().isNoContent());
		read(client, link.getId()).andExpect(status().isNoContent());
		list(client).andExpect(jsonPath("$", hasSize(1)))
			.andExpect(jsonPath("$[0].status").value("ENDED"))
			.andExpect(jsonPath("$[0].endedAt").value(notNullValue()))
			.andExpect(jsonPath("$[0].canSend").value(false));
	}

	@Test
	void showsTheOtherPersonsAvatar() throws Exception {
		AppUser coach = coach("coach@example.com");
		AppUser client = client("client@example.com", "Ana");
		CoachClient link = link(coach, client, RelationshipStatus.ACTIVE);
		list(coach).andExpect(jsonPath("$[0].other.avatar").value(nullValue()));
		jdbc.update("UPDATE app_user SET avatar = 'gym-fox' WHERE id = ?", client.getId());
		list(coach).andExpect(jsonPath("$[0].other.avatar").value("gym-fox"));
		list(client).andExpect(jsonPath("$[0].other.avatar").value(nullValue()));
		jdbc.update("UPDATE app_user SET avatar = 'coach-bear' WHERE id = ?", coach.getId());
		list(client).andExpect(jsonPath("$[0].other.avatar").value("coach-bear"));

		// An ended conversation is listed only when it has messages.
		sendOk(coach, link, "Hello");
		changeStatus(link, RelationshipStatus.ENDED);

		list(coach).andExpect(jsonPath("$[0].status").value("ENDED"))
			.andExpect(jsonPath("$[0].other.avatar").value("gym-fox"));
		list(client).andExpect(jsonPath("$[0].other.avatar").value("coach-bear"));
	}

	@Test
	void strangersAndAdminGet404() throws Exception {
		AppUser coach = coach("coach@example.com");
		AppUser client = client("client@example.com", "Ana");
		CoachClient link = link(coach, client, RelationshipStatus.ACTIVE);
		sendOk(coach, link, "Private");
		AppUser otherCoach = coach("other-coach@example.com");
		AppUser otherClient = client("other-client@example.com", "Bob");
		link(otherCoach, otherClient, RelationshipStatus.ACTIVE);
		AppUser admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "admin@example.com");

		for (AppUser stranger : List.of(otherCoach, otherClient, admin)) {
			expectCode(history(stranger, link.getId()), 404, "CONVERSATION_NOT_FOUND");
			expectCode(sendText(stranger, link.getId(), "Hi"), 404, "CONVERSATION_NOT_FOUND");
			expectCode(read(stranger, link.getId()), 404, "CONVERSATION_NOT_FOUND");
		}
		expectCode(history(coach, UUID.randomUUID()), 404, "CONVERSATION_NOT_FOUND");
		list(admin).andExpect(status().isForbidden());
		unread(admin).andExpect(status().isForbidden());
		unread(client).andExpect(jsonPath("$.count").value(1));
	}

	@Test
	void bodyTrimmedAndBounded() throws Exception {
		AppUser coach = coach("coach@example.com");
		AppUser client = client("client@example.com", "Ana");
		CoachClient link = link(coach, client, RelationshipStatus.ACTIVE);

		sendText(coach, link.getId(), "  hi  ").andExpect(status().isCreated()).andExpect(jsonPath("$.body").value("hi"));
		assertThat(jdbc.queryForObject("SELECT body FROM message", String.class)).isEqualTo("hi");
		expectField(sendText(coach, link.getId(), "   "), "body", "REQUIRED");
		String max = "😀".repeat(2000);
		sendText(coach, link.getId(), "  " + max + "  ").andExpect(status().isCreated())
			.andExpect(jsonPath("$.body").value(max));
		expectField(sendText(coach, link.getId(), max + "😀"), "body", "TOO_LONG");
		expectField(send(coach, link.getId(), "{}"), "body", "REQUIRED");
		assertThat(jdbc.queryForObject("SELECT count(*) FROM message", Long.class)).isEqualTo(2);
	}

	@Test
	void historyCursorStableOnTies() throws Exception {
		AppUser coach = coach("coach@example.com");
		AppUser client = client("client@example.com", "Ana");
		CoachClient link = link(coach, client, RelationshipStatus.ACTIVE);
		sendOk(coach, link, "m1");
		testClock.advance(Duration.ofSeconds(1));
		sendOk(client, link, "m2");
		testClock.advance(Duration.ofSeconds(1));
		sendOk(coach, link, "m3");
		sendOk(client, link, "m4");
		testClock.advance(Duration.ofSeconds(1));
		sendOk(coach, link, "m5");
		List<String> expected = jdbc.queryForList(
				"SELECT id::text FROM message WHERE coach_client_id = ? ORDER BY sent_at DESC, id DESC", String.class,
				link.getId());

		List<String> seen = new ArrayList<>();
		String before = null;
		boolean hasMore = true;
		int pages = 0;
		while (hasMore) {
			String response = history(client, link.getId(), before, 2).andExpect(status().isOk())
				.andReturn()
				.getResponse()
				.getContentAsString();
			List<String> ids = JsonPath.read(response, "$.items[*].id");
			seen.addAll(ids);
			hasMore = JsonPath.read(response, "$.hasMore");
			before = ids.get(ids.size() - 1);
			pages++;
		}
		assertThat(pages).isEqualTo(3);
		assertThat(seen).containsExactlyElementsOf(expected);
		List<String> bodies = jdbc.queryForList(
				"SELECT body FROM message WHERE coach_client_id = ? ORDER BY sent_at DESC, id DESC", String.class,
				link.getId());
		assertThat(bodies.get(0)).isEqualTo("m5");
		assertThat(bodies.subList(1, 3)).containsExactlyInAnyOrder("m3", "m4");
		assertThat(bodies.subList(3, 5)).containsExactly("m2", "m1");

		expectCode(history(client, link.getId(), UUID.randomUUID().toString(), 2), 404, "MESSAGE_NOT_FOUND");
		AppUser other = client("other@example.com", "Bob");
		CoachClient otherLink = link(coach, other, RelationshipStatus.ACTIVE);
		String foreign = sendOk(coach, otherLink, "elsewhere");
		expectCode(history(client, link.getId(), foreign, 2), 404, "MESSAGE_NOT_FOUND");
		history(client, link.getId(), null, 0).andExpect(status().isBadRequest());
		history(client, link.getId(), null, 101).andExpect(status().isBadRequest());
	}

	@Test
	void listOrderForCoach() throws Exception {
		AppUser coach = coach("coach@example.com");
		AppUser a = client("a@example.com", "Zoe");
		AppUser b = client("b@example.com", "Yan");
		AppUser c = client("c@example.com", "Ana");
		AppUser d = client("d@example.com", "Bogdan");
		AppUser e = client("e@example.com", "Aaron");
		CoachClient la = link(coach, a, RelationshipStatus.ACTIVE);
		CoachClient lb = link(coach, b, RelationshipStatus.ACTIVE);
		CoachClient lc = link(coach, c, RelationshipStatus.ACTIVE);
		CoachClient ld = link(coach, d, RelationshipStatus.PAUSED);
		CoachClient le = link(coach, e, RelationshipStatus.ACTIVE);
		sendOk(a, la, "t1");
		testClock.advance(Duration.ofMinutes(1));
		sendOk(b, lb, "t2");
		testClock.advance(Duration.ofMinutes(1));
		sendOk(e, le, "t3");
		changeStatus(le, RelationshipStatus.ENDED);

		list(coach).andExpect(status().isOk())
			.andExpect(jsonPath("$", hasSize(5)))
			.andExpect(jsonPath("$[*].id").value(org.hamcrest.Matchers.contains(lb.getId().toString(),
					la.getId().toString(), lc.getId().toString(), ld.getId().toString(), le.getId().toString())))
			.andExpect(jsonPath("$[0].other.firstName").value("Yan"))
			.andExpect(jsonPath("$[0].other.role").value("CLIENT"))
			.andExpect(jsonPath("$[0].unreadCount").value(1))
			.andExpect(jsonPath("$[2].lastMessage").value(nullValue()))
			.andExpect(jsonPath("$[2].unreadCount").value(0))
			.andExpect(jsonPath("$[4].canSend").value(false));
		unread(coach).andExpect(jsonPath("$.count").value(3));
	}

	@Test
	void listOrderForClient() throws Exception {
		AppUser past = coach("past@example.com");
		AppUser current = coach("current@example.com");
		AppUser client = client("client@example.com", "Ana");
		CoachClient old = link(past, client, RelationshipStatus.ACTIVE);
		sendOk(past, old, "Old news");
		changeStatus(old, RelationshipStatus.ENDED);
		testClock.advance(Duration.ofMinutes(1));
		CoachClient now = link(current, client, RelationshipStatus.ACTIVE);

		list(client).andExpect(status().isOk())
			.andExpect(jsonPath("$", hasSize(2)))
			.andExpect(jsonPath("$[0].id").value(now.getId().toString()))
			.andExpect(jsonPath("$[0].lastMessage").value(nullValue()))
			.andExpect(jsonPath("$[0].canSend").value(true))
			.andExpect(jsonPath("$[1].id").value(old.getId().toString()))
			.andExpect(jsonPath("$[1].canSend").value(false));
	}

	@Test
	void readOnlyMarksOthersMessages() throws Exception {
		AppUser coach = coach("coach@example.com");
		AppUser client = client("client@example.com", "Ana");
		CoachClient link = link(coach, client, RelationshipStatus.ACTIVE);
		sendOk(coach, link, "Unread by client");

		read(coach, link.getId()).andExpect(status().isNoContent());

		assertThat(events.stream(MessagesRead.class)).isEmpty();
		unread(client).andExpect(jsonPath("$.count").value(1));
		history(coach, link.getId()).andExpect(jsonPath("$.items[0].readAt").value(nullValue()));
	}

	@Test
	void sendRateLimited() throws Exception {
		AppUser coach = coach("coach@example.com");
		AppUser client = client("client@example.com", "Ana");
		CoachClient link = link(coach, client, RelationshipStatus.ACTIVE);
		for (int i = 0; i < 30; i++) {
			sendText(coach, link.getId(), "m" + i).andExpect(status().isCreated());
		}
		expectCode(sendText(coach, link.getId(), "one too many"), 429, "RATE_LIMITED");
		sendText(coach, link.getId(), "still too many").andExpect(header().exists("Retry-After"));
		sendText(client, link.getId(), "client has own bucket").andExpect(status().isCreated());
	}

	@Test
	void newCoachStartsNewConversation() throws Exception {
		AppUser coachA = coach("a@example.com");
		AppUser coachB = coach("b@example.com");
		AppUser client = client("client@example.com", "Ana");
		CoachClient withA = link(coachA, client, RelationshipStatus.ACTIVE);
		sendOk(coachA, withA, "From A");
		sendOk(client, withA, "To A");
		changeStatus(withA, RelationshipStatus.ENDED);
		CoachClient withB = link(coachB, client, RelationshipStatus.ACTIVE);

		list(client).andExpect(jsonPath("$", hasSize(2)))
			.andExpect(jsonPath("$[0].id").value(withB.getId().toString()))
			.andExpect(jsonPath("$[1].id").value(withA.getId().toString()));
		list(coachB).andExpect(jsonPath("$", hasSize(1)))
			.andExpect(jsonPath("$[0].id").value(withB.getId().toString()))
			.andExpect(jsonPath("$[0].lastMessage").value(nullValue()));
		history(coachB, withB.getId()).andExpect(jsonPath("$.items", hasSize(0)));
		expectCode(history(coachB, withA.getId()), 404, "CONVERSATION_NOT_FOUND");
		history(coachA, withA.getId()).andExpect(status().isOk()).andExpect(jsonPath("$.items", hasSize(2)));
		list(coachA).andExpect(jsonPath("$", hasSize(1))).andExpect(jsonPath("$[0].status").value("ENDED"));
	}

}
