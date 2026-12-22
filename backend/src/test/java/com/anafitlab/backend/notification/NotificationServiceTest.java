package com.anafitlab.backend.notification;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.sql.Timestamp;
import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.test.context.event.ApplicationEvents;
import org.springframework.test.context.event.RecordApplicationEvents;
import org.springframework.transaction.IllegalTransactionStateException;
import org.springframework.transaction.support.TransactionTemplate;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.notification.dto.NotificationPayload;
import com.anafitlab.backend.notification.dto.NotificationType;
import com.anafitlab.backend.notification.service.NotificationCleanup;
import com.anafitlab.backend.notification.service.NotificationCreated;
import com.anafitlab.backend.notification.service.NotificationService;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.MutableClock;
import com.anafitlab.backend.support.TestFixtures;
import com.anafitlab.backend.support.TestSupportConfig;

import tools.jackson.databind.json.JsonMapper;

@RecordApplicationEvents
class NotificationServiceTest extends IntegrationTestBase {

	private static final LocalDate DAY = LocalDate.of(2026, 12, 22);

	@Autowired
	NotificationService notifications;

	@Autowired
	NotificationCleanup cleanup;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	TransactionTemplate tx;

	@Autowired
	JdbcClient jdbc;

	@Autowired
	MutableClock clock;

	@Autowired
	JsonMapper json;

	@Autowired
	ApplicationEvents events;

	private AppUser coach;
	private AppUser client;

	@BeforeEach
	void users() {
		coach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach@x.test");
		client = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "c@x.test");
	}

	private record Row(UUID id, UUID userId, UUID relatedUserId, String type, String payload, String channel,
			String groupKey, Instant createdAt, Instant readAt) {
	}

	private List<Row> rows() {
		return jdbc.sql("SELECT * FROM notification ORDER BY created_at, id")
			.query((rs, i) -> new Row(rs.getObject("id", UUID.class), rs.getObject("user_id", UUID.class),
					rs.getObject("related_user_id", UUID.class), rs.getString("type"), rs.getString("payload"),
					rs.getString("channel"), rs.getString("group_key"), rs.getTimestamp("created_at").toInstant(),
					rs.getTimestamp("read_at") == null ? null : rs.getTimestamp("read_at").toInstant()))
			.list();
	}

	private Map<?, ?> parse(String payload) {
		return json.readValue(payload, Map.class);
	}

	private void send(UUID actor, UUID recipient, NotificationType type, NotificationPayload payload) {
		tx.executeWithoutResult(status -> notifications.notify(actor, recipient, type, payload));
	}

	private void sendGrouped(AppUser actor, NotificationPayload payload, LocalDate day) {
		tx.executeWithoutResult(status -> notifications.notifyGrouped(actor.getId(), coach.getId(),
				NotificationType.RECIPE_CUSTOMIZED, payload,
				NotificationService.groupKey(NotificationType.RECIPE_CUSTOMIZED, client.getId(), day)));
	}

	@Test
	void notifyWritesOneUnreadRow() {
		UUID reviewId = UUID.randomUUID();

		send(coach.getId(), client.getId(), NotificationType.WEEKLY_REVIEW_POSTED,
				NotificationPayload.weeklyReviewPosted(reviewId, LocalDate.of(2026, 12, 14)));

		assertThat(rows()).singleElement().satisfies(row -> {
			assertThat(row.userId()).isEqualTo(client.getId());
			assertThat(row.relatedUserId()).isEqualTo(coach.getId());
			assertThat(row.type()).isEqualTo("WEEKLY_REVIEW_POSTED");
			assertThat(row.channel()).isEqualTo("IN_APP");
			assertThat(row.groupKey()).isNull();
			assertThat(row.readAt()).isNull();
			assertThat(row.createdAt()).isEqualTo(TestSupportConfig.START);
			assertThat(parse(row.payload()))
				.isEqualTo(Map.of("reviewId", reviewId.toString(), "weekStart", "2026-12-14"));
		});
	}

	@Test
	void notifySkipsSelf() {
		send(coach.getId(), coach.getId(), NotificationType.RECIPE_CUSTOMIZED,
				NotificationPayload.recipeCustomized(DAY));
		sendGrouped(coach, NotificationPayload.recipeCustomized(DAY), DAY);

		assertThat(rows()).isEmpty();
		assertThat(events.stream(NotificationCreated.class)).isEmpty();
	}

	@Test
	void groupedRepeatResurfacesSameRow() {
		sendGrouped(client, NotificationPayload.recipeCustomized(DAY), DAY);
		UUID id = rows().getFirst().id();
		jdbc.sql("UPDATE notification SET read_at = ?").param(Timestamp.from(clock.instant())).update();
		clock.advance(Duration.ofHours(1));

		sendGrouped(client, NotificationPayload.recipeCustomized(DAY.plusDays(1)), DAY);

		assertThat(rows()).singleElement().satisfies(row -> {
			assertThat(row.id()).isEqualTo(id);
			assertThat(row.readAt()).isNull();
			assertThat(row.createdAt()).isEqualTo(clock.instant());
			assertThat(parse(row.payload())).isEqualTo(Map.of("date", "2026-12-23"));
		});
	}

	/** A client's day key outlives a coach change, so a re-surfaced row must name the current actor. */
	@Test
	void groupedRepeatByAnotherActorNamesThatActor() {
		AppUser newCoach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "new@x.test");
		String key = NotificationService.groupKey(NotificationType.NUTRITION_DAY_REVIEWED, client.getId(), DAY);
		for (AppUser actor : List.of(coach, newCoach)) {
			tx.executeWithoutResult(status -> notifications.notifyGrouped(actor.getId(), client.getId(),
					NotificationType.NUTRITION_DAY_REVIEWED, NotificationPayload.nutritionDayReviewed(DAY), key));
		}

		assertThat(rows()).singleElement()
			.satisfies(row -> assertThat(row.relatedUserId()).isEqualTo(newCoach.getId()));
	}

	@Test
	void otherGroupKeyIsAnotherRow() {
		sendGrouped(client, NotificationPayload.recipeCustomized(DAY), DAY);
		sendGrouped(client, NotificationPayload.recipeCustomized(DAY.plusDays(1)), DAY.plusDays(1));

		assertThat(rows()).hasSize(2);
	}

	@Test
	void notifyOutsideTransactionFails() {
		NotificationPayload payload = NotificationPayload.recipeCustomized(DAY);

		assertThatThrownBy(() -> notifications.notify(client.getId(), coach.getId(),
				NotificationType.RECIPE_CUSTOMIZED, payload))
			.isInstanceOf(IllegalTransactionStateException.class);
		assertThatThrownBy(() -> notifications.notifyGrouped(client.getId(), coach.getId(),
				NotificationType.RECIPE_CUSTOMIZED, payload, "key"))
			.isInstanceOf(IllegalTransactionStateException.class);
	}

	@Test
	void eventPublishedPerWrittenRow() {
		send(coach.getId(), client.getId(), NotificationType.MEAL_PLAN_ASSIGNED,
				NotificationPayload.mealPlanAssigned(UUID.randomUUID(), "Cut", DAY));
		UUID single = rows().getFirst().id();
		sendGrouped(client, NotificationPayload.recipeCustomized(DAY), DAY);
		sendGrouped(client, NotificationPayload.recipeCustomized(DAY), DAY);
		UUID grouped = rows().stream().filter(row -> row.groupKey() != null).findFirst().orElseThrow().id();

		assertThat(events.stream(NotificationCreated.class)).containsExactly(
				new NotificationCreated(client.getId(), single), new NotificationCreated(coach.getId(), grouped),
				new NotificationCreated(coach.getId(), grouped));
	}

	@Test
	void cleanupDeletesOlderThan90Days() {
		Instant now = clock.instant();
		clock.set(now.minus(Duration.ofDays(91)));
		send(coach.getId(), client.getId(), NotificationType.NUTRITION_DAY_REVIEWED,
				NotificationPayload.nutritionDayReviewed(DAY));
		clock.set(now.minus(Duration.ofDays(89)));
		send(coach.getId(), client.getId(), NotificationType.NUTRITION_DAY_REVIEWED,
				NotificationPayload.nutritionDayReviewed(DAY));
		clock.set(now);

		cleanup.run();

		assertThat(rows()).extracting(Row::createdAt).containsExactly(now.minus(Duration.ofDays(89)));
	}

	@Test
	void groupKeyFormat() {
		UUID id = UUID.randomUUID();

		assertThat(NotificationService.groupKey(NotificationType.RECIPE_CUSTOMIZED, id, DAY))
			.isEqualTo("RECIPE_CUSTOMIZED:" + id + ":2026-12-22");
	}

}
