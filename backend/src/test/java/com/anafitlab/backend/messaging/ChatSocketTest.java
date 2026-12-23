package com.anafitlab.backend.messaging;

import static com.anafitlab.backend.support.StompTestClient.ORIGIN;
import static com.anafitlab.backend.support.StompTestClient.QUIET_MILLIS;
import static com.anafitlab.backend.support.StompTestClient.WAIT_SECONDS;
import static com.anafitlab.backend.support.StompTestClient.expectErrorAndClosed;
import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.time.Duration;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.TimeUnit;

import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.messaging.simp.stomp.StompHeaders;
import org.springframework.messaging.simp.stomp.StompSession;
import org.springframework.transaction.support.TransactionTemplate;
import org.springframework.web.client.RestClient;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.auth.service.AccountSuspended;
import com.anafitlab.backend.client.entity.CoachClient;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.messaging.config.StompSessionExpiry;
import com.anafitlab.backend.messaging.entity.Message;
import com.anafitlab.backend.messaging.service.MessageSent;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.MutableClock;
import com.anafitlab.backend.support.StompTestClient;
import com.anafitlab.backend.support.StompTestClient.Client;
import com.anafitlab.backend.support.TestFixtures;

/**
 * STOMP over a real WebSocket on a random port. Inherits the profile, Testcontainers/test-support imports and the
 * per-test reset (clock, rate limiter, truncate) from {@link IntegrationTestBase}; only the web environment differs.
 */
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class ChatSocketTest extends IntegrationTestBase {

	private static final String CHAT_QUEUE = "/queue/chat";

	@LocalServerPort
	int port;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	MutableClock clock;

	@Autowired
	StompSessionExpiry expiry;

	@Autowired
	SimpMessagingTemplate messaging;

	@Autowired
	ApplicationEventPublisher publisher;

	@Autowired
	TransactionTemplate transactions;

	@Autowired
	JdbcTemplate jdbc;

	private StompTestClient stomp;
	private RestClient rest;

	@BeforeEach
	void setUp() {
		stomp = new StompTestClient(port, messaging);
		rest = RestClient.create("http://localhost:" + port + "/api/v1");
	}

	@AfterEach
	void tearDown() {
		stomp.close();
	}

	// --- helpers ---

	private AppUser user(Role role, String email) {
		return fixtures.user(role, UserStatus.ACTIVE, email, "Test", email);
	}

	private Client connect(AppUser user) throws Exception {
		return stomp.connect(fixtures.bearer(user));
	}

	/** Connects, subscribes to the chat queue and waits until a probe pushed to the user arrives. */
	private Client subscribed(AppUser user) throws Exception {
		Client c = connect(user);
		stomp.subscribe(c, user.getId(), CHAT_QUEUE);
		return c;
	}

	private void expectRejectedConnect(String authorization) throws Exception {
		expectRejectedConnect(authorization, "Unauthorized");
	}

	private void expectRejectedConnect(String authorization, String reason) throws Exception {
		Client c = stomp.newClient();
		CompletableFuture<StompSession> future = stomp.connectAsync(c, authorization, ORIGIN);
		assertThatThrownBy(() -> future.get(WAIT_SECONDS, TimeUnit.SECONDS)).isInstanceOf(ExecutionException.class);
		StompHeaders error = c.errors.poll(WAIT_SECONDS, TimeUnit.SECONDS);
		assertThat(error).as("ERROR frame for %s", authorization).isNotNull();
		assertThat(error.getFirst("message")).isEqualTo(reason);
	}

	private int sendMessage(AppUser actor, UUID conversationId, String body) {
		return rest.post()
			.uri("/conversations/{id}/messages", conversationId)
			.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor))
			.contentType(MediaType.APPLICATION_JSON)
			.body("{\"body\":\"" + body + "\"}")
			.exchange((request, response) -> response.getStatusCode().value());
	}

	private int markRead(AppUser actor, UUID conversationId) {
		return rest.post()
			.uri("/conversations/{id}/read", conversationId)
			.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor))
			.exchange((request, response) -> response.getStatusCode().value());
	}

	// --- CONNECT ---

	@Test
	void connectWithoutTokenRejected() throws Exception {
		expectRejectedConnect(null);
	}

	@Test
	void connectWithBadTokenRejected() throws Exception {
		AppUser coach = user(Role.COACH, "coach@example.com");
		expectRejectedConnect("Bearer not-a-jwt");
		String valid = fixtures.bearer(coach);
		expectRejectedConnect(valid.substring(0, valid.length() - 4) + "AAAA");
		expectRejectedConnect(valid.substring("Bearer ".length()));
		expectRejectedConnect("Basic " + valid.substring("Bearer ".length()));

		clock.advance(Duration.ofMinutes(16));
		expectRejectedConnect(valid);
	}

	@Test
	void adminRejected() throws Exception {
		expectRejectedConnect(fixtures.bearer(user(Role.ADMIN, "admin@example.com")));
	}

	@Test
	void userWithoutConsentRejected() throws Exception {
		expectRejectedConnect(fixtures.bearer(fixtures.userWithoutConsent(Role.CLIENT, UserStatus.ACTIVE,
				"old@example.com", "Old", "User")), "Consent required");
	}

	@Test
	void foreignOriginRejected() throws Exception {
		Client c = stomp.newClient();
		CompletableFuture<StompSession> future = stomp.connectAsync(c,
				fixtures.bearer(user(Role.COACH, "coach@example.com")), "http://evil.test");
		assertThatThrownBy(() -> future.get(WAIT_SECONDS, TimeUnit.SECONDS)).isInstanceOf(ExecutionException.class);
	}

	@Test
	void connectedSessionCanSubscribeToOwnQueue() throws Exception {
		AppUser client = user(Role.CLIENT, "client@example.com");
		Client c = subscribed(client);
		assertThat(c.session.isConnected()).isTrue();
		assertThat(c.errors).isEmpty();
	}

	// --- SUBSCRIBE / SEND ---

	@Test
	void subscribeElsewhereRejected() throws Exception {
		AppUser coach = user(Role.COACH, "coach@example.com");
		AppUser client = user(Role.CLIENT, "client@example.com");
		for (String destination : List.of("/topic/x", "/user/queue/other", "/queue/chat",
				"/user/" + client.getId() + "/queue/chat", "/user/queue/chat/x", "/user/queue/chat-" + client.getId())) {
			Client c = connect(coach);
			c.session.subscribe(destination, c.frames());
			expectErrorAndClosed(c);
		}
	}

	@Test
	void sendFrameRejected() throws Exception {
		AppUser coach = user(Role.COACH, "coach@example.com");
		AppUser client = user(Role.CLIENT, "client@example.com");
		Client clientSocket = subscribed(client);
		Client coachSocket = connect(coach);

		coachSocket.session.send("/user/" + client.getId() + "/queue/chat",
				"{\"type\":\"MESSAGE\",\"conversationId\":\"" + UUID.randomUUID() + "\"}");

		expectErrorAndClosed(coachSocket);
		assertThat(clientSocket.events.poll(QUIET_MILLIS, TimeUnit.MILLISECONDS)).isNull();
	}

	// --- pushes ---

	@Test
	void messagePushedToBothAfterCommit() throws Exception {
		AppUser coach = user(Role.COACH, "coach@example.com");
		AppUser client = user(Role.CLIENT, "client@example.com");
		AppUser stranger = user(Role.COACH, "stranger@example.com");
		CoachClient link = fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		Client coachSocket = subscribed(coach);
		Client clientSocket = subscribed(client);
		Client strangerSocket = subscribed(stranger);

		assertThat(sendMessage(coach, link.getId(), "Hello")).isEqualTo(201);

		Map<String, Object> toCoach = coachSocket.events.poll(WAIT_SECONDS, TimeUnit.SECONDS);
		Map<String, Object> toClient = clientSocket.events.poll(WAIT_SECONDS, TimeUnit.SECONDS);
		assertThat(toCoach).isNotNull();
		assertThat(toClient).isNotNull();
		for (Map<String, Object> event : List.of(toCoach, toClient)) {
			assertThat(event).containsEntry("type", "MESSAGE")
				.containsEntry("conversationId", link.getId().toString());
			@SuppressWarnings("unchecked")
			Map<String, Object> message = (Map<String, Object>) event.get("message");
			assertThat(message).containsEntry("body", "Hello")
				.containsEntry("senderId", coach.getId().toString())
				.containsEntry("sentAt", "2026-01-15T10:00:00Z")
				.containsEntry("readAt", null)
				.containsKey("id");
		}
		assertThat(toCoach).extractingByKey("message").extracting("mine").isEqualTo(true);
		assertThat(toClient).extractingByKey("message").extracting("mine").isEqualTo(false);
		assertThat(strangerSocket.events.poll(QUIET_MILLIS, TimeUnit.MILLISECONDS)).isNull();
		assertThat(coachSocket.events).isEmpty();
		assertThat(clientSocket.events).isEmpty();
	}

	@Test
	void readPushedToSender() throws Exception {
		AppUser coach = user(Role.COACH, "coach@example.com");
		AppUser client = user(Role.CLIENT, "client@example.com");
		CoachClient link = fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		assertThat(sendMessage(coach, link.getId(), "Hello")).isEqualTo(201);
		Client coachSocket = subscribed(coach);
		Client clientSocket = subscribed(client);

		clock.advance(Duration.ofMinutes(1));
		assertThat(markRead(client, link.getId())).isEqualTo(204);

		Map<String, Object> event = coachSocket.events.poll(WAIT_SECONDS, TimeUnit.SECONDS);
		assertThat(event).containsEntry("type", "READ")
			.containsEntry("conversationId", link.getId().toString())
			.containsEntry("readAt", "2026-01-15T10:01:00Z");
		assertThat(clientSocket.events.poll(QUIET_MILLIS, TimeUnit.MILLISECONDS)).isNull();

		// Nothing left to mark: no second READ.
		assertThat(markRead(client, link.getId())).isEqualTo(204);
		assertThat(coachSocket.events.poll(QUIET_MILLIS, TimeUnit.MILLISECONDS)).isNull();
	}

	@Test
	void failedSendPushesNothing() throws Exception {
		AppUser coach = user(Role.COACH, "coach@example.com");
		AppUser client = user(Role.CLIENT, "client@example.com");
		CoachClient link = fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		Client coachSocket = subscribed(coach);
		Client clientSocket = subscribed(client);

		assertThat(sendMessage(coach, link.getId(), "x".repeat(2001))).isEqualTo(400);

		assertThat(clientSocket.events.poll(QUIET_MILLIS, TimeUnit.MILLISECONDS)).isNull();
		assertThat(coachSocket.events).isEmpty();
	}

	@Test
	void rolledBackSendPushesNothing() throws Exception {
		AppUser coach = user(Role.COACH, "coach@example.com");
		AppUser client = user(Role.CLIENT, "client@example.com");
		CoachClient link = fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		Client clientSocket = subscribed(client);

		transactions.executeWithoutResult(status -> {
			publisher.publishEvent(new MessageSent(link.getId(), coach.getId(), client.getId(),
					new Message(link.getId(), coach.getId(), "never", clock.instant())));
			status.setRollbackOnly();
		});

		assertThat(clientSocket.events.poll(QUIET_MILLIS, TimeUnit.MILLISECONDS)).isNull();
	}

	// --- expiry ---

	@Test
	void expiredSessionClosed() throws Exception {
		AppUser coach = user(Role.COACH, "coach@example.com");
		Client c = subscribed(coach);

		expiry.closeExpired();
		stomp.awaitLive(c, coach.getId(), CHAT_QUEUE);
		assertThat(c.session.isConnected()).isTrue();

		clock.advance(Duration.ofMinutes(15).plusSeconds(1));
		expiry.closeExpired();

		assertThat(expectErrorAndClosed(c).getFirst("message")).isEqualTo("Token expired");
		assertThat(c.session.isConnected()).isFalse();
	}

	// --- suspension ---

	@Test
	void suspendingClosesTheSocketAndRefusesReconnect() throws Exception {
		AppUser coach = user(Role.COACH, "coach@example.com");
		String bearer = fixtures.bearer(coach);
		Client c = subscribed(coach);

		transactions.executeWithoutResult(status -> {
			jdbc.update("UPDATE app_user SET status = 'SUSPENDED' WHERE id = ?", coach.getId());
			publisher.publishEvent(new AccountSuspended(coach.getId()));
		});

		assertThat(expectErrorAndClosed(c).getFirst("message")).isEqualTo("Account suspended");
		assertThat(c.session.isConnected()).isFalse();
		expectRejectedConnect(bearer);
	}

	// --- account deletion ---

	private int deleteAccount(String authorization) {
		return rest.method(HttpMethod.DELETE)
			.uri("/me")
			.header(HttpHeaders.AUTHORIZATION, authorization)
			.contentType(MediaType.APPLICATION_JSON)
			.body("{\"password\":\"" + TestFixtures.PASSWORD + "\"}")
			.exchange((request, response) -> response.getStatusCode().value());
	}

	@Test
	void deletingClientClosesTheirSessionAndNotifiesCoach() throws Exception {
		AppUser coach = user(Role.COACH, "coach@example.com");
		AppUser client = user(Role.CLIENT, "client@example.com");
		CoachClient link = fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		Client coachSocket = subscribed(coach);
		Client clientSocket = subscribed(client);
		String token = fixtures.bearer(client);

		assertThat(deleteAccount(token)).isEqualTo(204);

		assertThat(expectErrorAndClosed(clientSocket).getFirst("message")).isEqualTo("Account deleted");
		assertThat(coachSocket.events.poll(WAIT_SECONDS, TimeUnit.SECONDS))
			.containsEntry("type", "CONVERSATION_DELETED")
			.containsEntry("conversationId", link.getId().toString());
		assertThat(coachSocket.session.isConnected()).isTrue();
		assertThat(coachSocket.errors).isEmpty();
		expectRejectedConnect(token);
	}

	@Test
	void noCoachNoEvent() throws Exception {
		AppUser coach = user(Role.COACH, "coach@example.com");
		AppUser client = user(Role.CLIENT, "client@example.com");
		fixtures.link(coach, client, RelationshipStatus.ENDED);
		Client coachSocket = subscribed(coach);

		assertThat(deleteAccount(fixtures.bearer(client))).isEqualTo(204);

		assertThat(coachSocket.events.poll(QUIET_MILLIS, TimeUnit.MILLISECONDS)).isNull();
		assertThat(coachSocket.errors).isEmpty();
	}

}
