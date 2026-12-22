package com.anafitlab.backend.notification;

import static com.anafitlab.backend.support.StompTestClient.QUIET_MILLIS;
import static com.anafitlab.backend.support.StompTestClient.WAIT_SECONDS;
import static com.anafitlab.backend.support.StompTestClient.expectErrorAndClosed;
import static org.assertj.core.api.Assertions.assertThat;

import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.TimeUnit;

import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.messaging.simp.SimpMessagingTemplate;
import org.springframework.transaction.support.TransactionTemplate;
import org.springframework.web.client.RestClient;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.client.entity.CoachClient;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.notification.dto.NotificationPayload;
import com.anafitlab.backend.notification.dto.NotificationType;
import com.anafitlab.backend.notification.service.NotificationService;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.StompTestClient;
import com.anafitlab.backend.support.StompTestClient.Client;
import com.anafitlab.backend.support.TestFixtures;
import com.anafitlab.backend.support.TestSupportConfig;

/** Live notification events over a real WebSocket. */
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class NotificationSocketTest extends IntegrationTestBase {

	private static final String CHAT_QUEUE = "/queue/chat";
	private static final String QUEUE = "/queue/notifications";
	private static final LocalDate MONDAY = LocalDate.of(2026, 12, 14);

	@LocalServerPort
	int port;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	SimpMessagingTemplate messaging;

	@Autowired
	NotificationService notifications;

	@Autowired
	TransactionTemplate tx;

	@Autowired
	JdbcClient jdbc;

	private StompTestClient stomp;
	private RestClient rest;
	private AppUser coach;
	private AppUser client;
	private CoachClient link;

	@BeforeEach
	void setUp() {
		stomp = new StompTestClient(port, messaging);
		rest = RestClient.create("http://localhost:" + port + "/api/v1");
		coach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach@x.test", "Ana", "Pop");
		client = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "c@x.test", "Dan", "Ionescu");
		link = fixtures.link(coach, client, RelationshipStatus.ACTIVE);
	}

	@AfterEach
	void tearDown() {
		stomp.close();
	}

	// --- helpers ---

	private Client subscribed(AppUser user) throws Exception {
		Client c = stomp.connect(fixtures.bearer(user));
		stomp.subscribe(c, user.getId(), QUEUE);
		return c;
	}

	private void dayReviewed() {
		notifications.notify(coach.getId(), client.getId(), NotificationType.NUTRITION_DAY_REVIEWED,
				NotificationPayload.nutritionDayReviewed(MONDAY));
	}

	private void workoutCompletedGrouped(int stars) {
		tx.executeWithoutResult(s -> notifications.notifyGrouped(client.getId(), coach.getId(),
				NotificationType.WORKOUT_COMPLETED,
				NotificationPayload.workoutCompleted(UUID.randomUUID(), "Legs", stars),
				NotificationService.groupKey(NotificationType.WORKOUT_COMPLETED, client.getId(), MONDAY)));
	}

	private UUID onlyNotificationId() {
		return jdbc.sql("SELECT id FROM notification").query(UUID.class).single();
	}

	private int post(AppUser actor, String path, String body, Object... vars) {
		return rest.post()
			.uri(path, vars)
			.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor))
			.contentType(MediaType.APPLICATION_JSON)
			.body(body)
			.exchange((request, response) -> response.getStatusCode().value());
	}

	private static Map<String, Object> next(Client c) throws InterruptedException {
		Map<String, Object> event = c.events.poll(WAIT_SECONDS, TimeUnit.SECONDS);
		assertThat(event).as("event").isNotNull();
		return event;
	}

	private static void expectQuiet(Client c) throws InterruptedException {
		assertThat(c.events.poll(QUIET_MILLIS, TimeUnit.MILLISECONDS)).isNull();
	}

	@SuppressWarnings("unchecked")
	private static Map<String, Object> notification(Map<String, Object> event) {
		return (Map<String, Object>) event.get("notification");
	}

	// --- tests ---

	@Test
	void sessionCanSubscribeToBothQueues() throws Exception {
		Client c = stomp.connect(fixtures.bearer(client));
		stomp.subscribe(c, client.getId(), CHAT_QUEUE);
		stomp.subscribe(c, client.getId(), QUEUE);

		assertThat(post(coach, "/conversations/{id}/messages", "{\"body\":\"Hello\"}", link.getId())).isEqualTo(201);

		assertThat(next(c)).containsEntry("type", "MESSAGE");
		assertThat(c.errors).isEmpty();
	}

	@Test
	void createdPushedToRecipientAfterCommit() throws Exception {
		Client recipient = subscribed(client);
		Client actor = subscribed(coach);

		tx.executeWithoutResult(s -> dayReviewed());

		Map<String, Object> event = next(recipient);
		assertThat(event).containsEntry("type", "NOTIFICATION_CREATED").containsEntry("unreadCount", 1);
		assertThat(notification(event)).containsEntry("id", onlyNotificationId().toString())
			.containsEntry("type", "NUTRITION_DAY_REVIEWED")
			.containsEntry("payload", Map.of("date", "2026-12-14"))
			.containsEntry("relatedUser",
					Map.of("id", coach.getId().toString(), "firstName", "Ana", "lastName", "Pop"))
			.containsEntry("createdAt", TestSupportConfig.START.toString())
			.containsEntry("readAt", null)
			.containsEntry("available", true);
		expectQuiet(actor);
		assertThat(recipient.events).isEmpty();
	}

	@Test
	void resurfacedGroupedRowPushedAgain() throws Exception {
		Client recipient = subscribed(coach);

		workoutCompletedGrouped(3);
		Map<String, Object> first = next(recipient);
		workoutCompletedGrouped(5);
		Map<String, Object> second = next(recipient);

		assertThat(second).containsEntry("type", "NOTIFICATION_CREATED").containsEntry("unreadCount", 1);
		assertThat(notification(second)).containsEntry("id", notification(first).get("id"));
		assertThat(notification(second)).extractingByKey("payload").extracting("stars").isEqualTo(5);
	}

	@Test
	void rolledBackNotifyPushesNothing() throws Exception {
		Client recipient = subscribed(client);

		tx.executeWithoutResult(status -> {
			dayReviewed();
			status.setRollbackOnly();
		});

		expectQuiet(recipient);
	}

	@Test
	void readPushedToAllOwnSessions() throws Exception {
		tx.executeWithoutResult(s -> dayReviewed());
		UUID id = onlyNotificationId();
		Client first = subscribed(client);
		Client second = subscribed(client);
		Client other = subscribed(coach);

		assertThat(post(client, "/notifications/{id}/read", "", id)).isEqualTo(204);

		for (Client c : List.of(first, second)) {
			assertThat(next(c)).isEqualTo(Map.of("type", "NOTIFICATIONS_READ", "unreadCount", 0));
		}
		expectQuiet(other);

		// Nothing left to mark: no second event.
		assertThat(post(client, "/notifications/{id}/read", "", id)).isEqualTo(204);
		expectQuiet(first);
	}

	@Test
	void subscribeToOtherQueueStillRejected() throws Exception {
		for (String destination : List.of("/user/queue/other", "/queue/notifications",
				"/user/" + client.getId() + "/queue/notifications", "/user/queue/notifications/x",
				"/user/queue/notifications-" + client.getId())) {
			Client c = stomp.connect(fixtures.bearer(coach));
			c.session.subscribe(destination, c.frames());
			expectErrorAndClosed(c);
		}
	}

}
