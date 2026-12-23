package com.anafitlab.backend.notification;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.sql.Timestamp;
import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.test.context.event.ApplicationEvents;
import org.springframework.test.context.event.RecordApplicationEvents;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.transaction.support.TransactionTemplate;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.client.entity.CoachClient;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.client.repository.CoachClientRepository;
import com.anafitlab.backend.notification.dto.NotificationPayload;
import com.anafitlab.backend.notification.dto.NotificationType;
import com.anafitlab.backend.notification.service.NotificationService;
import com.anafitlab.backend.notification.service.NotificationsRead;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.MutableClock;
import com.anafitlab.backend.support.TestFixtures;
import com.anafitlab.backend.support.TestSupportConfig;
import com.jayway.jsonpath.JsonPath;

@RecordApplicationEvents
class NotificationsApiTest extends IntegrationTestBase {

	private static final LocalDate MONDAY = LocalDate.of(2026, 12, 14);

	@Autowired
	MockMvc mockMvc;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	CoachClientRepository links;

	@Autowired
	NotificationService notifications;

	@Autowired
	TransactionTemplate tx;

	@Autowired
	JdbcClient jdbc;

	@Autowired
	MutableClock clock;

	@Autowired
	ApplicationEvents events;

	private AppUser coach;
	private AppUser client;

	@BeforeEach
	void users() {
		coach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach@x.test", "Ana", "Pop");
		client = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "c@x.test", "Dan", "Ionescu");
	}

	private UUID send(AppUser actor, AppUser recipient, NotificationType type, NotificationPayload payload) {
		tx.executeWithoutResult(s -> notifications.notify(actor.getId(), recipient.getId(), type, payload));
		UUID id = jdbc.sql("SELECT id FROM notification ORDER BY created_at DESC LIMIT 1").query(UUID.class).single();
		clock.advance(Duration.ofSeconds(1));
		return id;
	}

	private UUID dayReviewed() {
		return send(coach, client, NotificationType.NUTRITION_DAY_REVIEWED,
				NotificationPayload.nutritionDayReviewed(MONDAY));
	}

	private ResultActions call(AppUser actor, String path, Object... vars) throws Exception {
		return mockMvc.perform(get("/api/v1" + path, vars).header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor)));
	}

	private ResultActions submit(AppUser actor, String path, Object... vars) throws Exception {
		return mockMvc.perform(post("/api/v1" + path, vars).header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor)));
	}

	private Instant readAt(UUID id) {
		return jdbc.sql("SELECT read_at FROM notification WHERE id = ?")
			.param(id)
			.query((rs, i) -> rs.getTimestamp(1) == null ? null : rs.getTimestamp(1).toInstant())
			.list()
			.getFirst();
	}

	/** The {@code available} flag of one notification as the user's list shows it. */
	private boolean available(AppUser user, UUID id) throws Exception {
		String body = call(user, "/notifications?size=50").andExpect(status().isOk())
			.andReturn().getResponse().getContentAsString();
		List<Boolean> found = JsonPath.read(body, "$.items[?(@.id == '" + id + "')].available");
		assertThat(found).hasSize(1);
		return found.getFirst();
	}

	@Test
	void listNewestFirstWithPaging() throws Exception {
		UUID first = dayReviewed();
		UUID second = dayReviewed();
		UUID third = dayReviewed();

		call(client, "/notifications?size=2").andExpect(status().isOk())
			.andExpect(jsonPath("$.items", hasSize(2)))
			.andExpect(jsonPath("$.items[0].id").value(third.toString()))
			.andExpect(jsonPath("$.items[1].id").value(second.toString()))
			.andExpect(jsonPath("$.page").value(0))
			.andExpect(jsonPath("$.size").value(2))
			.andExpect(jsonPath("$.totalItems").value(3))
			.andExpect(jsonPath("$.totalPages").value(2));
		call(client, "/notifications?size=2&page=1").andExpect(status().isOk())
			.andExpect(jsonPath("$.items", hasSize(1)))
			.andExpect(jsonPath("$.items[0].id").value(first.toString()));
		call(client, "/notifications").andExpect(jsonPath("$.size").value(20));
	}

	@Test
	void listShowsRelatedUserAndPayload() throws Exception {
		UUID reviewId = UUID.randomUUID();
		UUID id = send(coach, client, NotificationType.WEEKLY_REVIEW_POSTED,
				NotificationPayload.weeklyReviewPosted(reviewId, MONDAY));

		call(client, "/notifications").andExpect(status().isOk())
			.andExpect(jsonPath("$.items[0].id").value(id.toString()))
			.andExpect(jsonPath("$.items[0].type").value("WEEKLY_REVIEW_POSTED"))
			.andExpect(jsonPath("$.items[0].relatedUser.id").value(coach.getId().toString()))
			.andExpect(jsonPath("$.items[0].relatedUser.firstName").value("Ana"))
			.andExpect(jsonPath("$.items[0].relatedUser.lastName").value("Pop"))
			.andExpect(jsonPath("$.items[0].payload.weekStart").value("2026-12-14"))
			.andExpect(jsonPath("$.items[0].payload.reviewId").value(reviewId.toString()))
			.andExpect(jsonPath("$.items[0].payload.workoutId").doesNotExist())
			.andExpect(jsonPath("$.items[0].createdAt").value(TestSupportConfig.START.toString()))
			.andExpect(jsonPath("$.items[0].readAt").value(nullValue()));
	}

	@Test
	void listOnlyOwnRows() throws Exception {
		UUID own = dayReviewed();
		send(client, coach, NotificationType.RECIPE_CUSTOMIZED, NotificationPayload.recipeCustomized(MONDAY));

		call(client, "/notifications").andExpect(jsonPath("$.items", hasSize(1)))
			.andExpect(jsonPath("$.items[0].id").value(own.toString()))
			.andExpect(jsonPath("$.totalItems").value(1));
	}

	@Test
	void sizeAbove50Rejected() throws Exception {
		call(client, "/notifications?size=50").andExpect(status().isOk());
		call(client, "/notifications?size=51").andExpect(status().isBadRequest());
		call(client, "/notifications?size=0").andExpect(status().isBadRequest());
		call(client, "/notifications?page=-1").andExpect(status().isBadRequest());
	}

	@Test
	void unreadCountCountsOnlyUnread() throws Exception {
		UUID read = dayReviewed();
		dayReviewed();
		dayReviewed();
		send(client, coach, NotificationType.RECIPE_CUSTOMIZED, NotificationPayload.recipeCustomized(MONDAY));
		jdbc.sql("UPDATE notification SET read_at = ? WHERE id = ?")
			.param(Timestamp.from(clock.instant()))
			.param(read)
			.update();

		call(client, "/notifications/unread-count").andExpect(status().isOk()).andExpect(jsonPath("$.count").value(2));
	}

	@Test
	void markReadSetsReadAtOnce() throws Exception {
		UUID id = dayReviewed();
		Instant now = clock.instant();

		submit(client, "/notifications/{id}/read", id).andExpect(status().isNoContent());
		assertThat(readAt(id)).isEqualTo(now);
		clock.advance(Duration.ofMinutes(1));

		submit(client, "/notifications/{id}/read", id).andExpect(status().isNoContent());
		assertThat(readAt(id)).isEqualTo(now);
		call(client, "/notifications").andExpect(jsonPath("$.items[0].readAt").value(now.toString()));
	}

	@Test
	void markReadOthersOrMissingIs404() throws Exception {
		UUID id = dayReviewed();

		submit(coach, "/notifications/{id}/read", id).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("NOTIFICATION_NOT_FOUND"));
		submit(client, "/notifications/{id}/read", UUID.randomUUID()).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("NOTIFICATION_NOT_FOUND"));
		assertThat(readAt(id)).isNull();
	}

	@Test
	void markAllRead() throws Exception {
		dayReviewed();
		dayReviewed();
		UUID coachs = send(client, coach, NotificationType.RECIPE_CUSTOMIZED,
				NotificationPayload.recipeCustomized(MONDAY));

		submit(client, "/notifications/read-all").andExpect(status().isNoContent());

		call(client, "/notifications/unread-count").andExpect(jsonPath("$.count").value(0));
		assertThat(readAt(coachs)).isNull();
	}

	@Test
	void adminForbiddenAnonymousUnauthorized() throws Exception {
		AppUser admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "admin@x.test");
		UUID id = dayReviewed();

		call(admin, "/notifications").andExpect(status().isForbidden());
		call(admin, "/notifications/unread-count").andExpect(status().isForbidden());
		submit(admin, "/notifications/{id}/read", id).andExpect(status().isForbidden());
		submit(admin, "/notifications/read-all").andExpect(status().isForbidden());

		mockMvc.perform(get("/api/v1/notifications")).andExpect(status().isUnauthorized());
		mockMvc.perform(get("/api/v1/notifications/unread-count")).andExpect(status().isUnauthorized());
		mockMvc.perform(post("/api/v1/notifications/{id}/read", id)).andExpect(status().isUnauthorized());
		mockMvc.perform(post("/api/v1/notifications/read-all")).andExpect(status().isUnauthorized());
	}

	@Test
	void availabilityFollowsRelationship() throws Exception {
		CoachClient link = fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		UUID workout = booking();
		UUID completed = send(client, coach, NotificationType.WORKOUT_COMPLETED,
				NotificationPayload.workoutCompleted(workout, "Legs", 4));
		UUID skipped = send(client, coach, NotificationType.WORKOUT_SKIPPED,
				NotificationPayload.workoutSkipped(workout, "Legs"));
		UUID customized = send(client, coach, NotificationType.RECIPE_CUSTOMIZED,
				NotificationPayload.recipeCustomized(MONDAY));
		UUID assigned = send(coach, client, NotificationType.WORKOUT_ASSIGNED,
				NotificationPayload.workoutBooked(workout, "Legs", MONDAY));

		for (UUID id : List.of(completed, skipped, customized)) {
			assertThat(available(coach, id)).isTrue();
		}

		setStatus(link, RelationshipStatus.PAUSED);
		for (UUID id : List.of(completed, skipped, customized)) {
			assertThat(available(coach, id)).isTrue();
		}

		setStatus(link, RelationshipStatus.ENDED);
		for (UUID id : List.of(completed, skipped, customized)) {
			assertThat(available(coach, id)).isFalse();
		}
		assertThat(available(client, assigned)).isTrue();
	}

	@Test
	void deletedTargetIsUnavailable() throws Exception {
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		UUID workout = booking();
		UUID plan = jdbc.sql("INSERT INTO workout_plan (coach_id, name) VALUES (?, 'Plan') RETURNING id")
			.param(coach.getId())
			.query(UUID.class)
			.single();
		UUID mealPlan = jdbc.sql("INSERT INTO meal_plan (coach_id, name, cycle_days) VALUES (?, 'Cut', 7) RETURNING id")
			.param(coach.getId())
			.query(UUID.class)
			.single();
		UUID review = jdbc.sql("""
				INSERT INTO weekly_review (client_id, coach_id, week_start, rating, message)
				VALUES (?, ?, ?, 5, 'Good') RETURNING id
				""").params(client.getId(), coach.getId(), MONDAY).query(UUID.class).single();

		UUID booked = send(coach, client, NotificationType.WORKOUT_ASSIGNED,
				NotificationPayload.workoutBooked(workout, "Legs", MONDAY));
		UUID planned = send(coach, client, NotificationType.WORKOUT_ASSIGNED,
				NotificationPayload.workoutPlanAssigned(plan, "Plan", MONDAY));
		UUID meals = send(coach, client, NotificationType.MEAL_PLAN_ASSIGNED,
				NotificationPayload.mealPlanAssigned(mealPlan, "Cut", MONDAY));
		UUID posted = send(coach, client, NotificationType.WEEKLY_REVIEW_POSTED,
				NotificationPayload.weeklyReviewPosted(review, MONDAY));
		UUID completed = send(client, coach, NotificationType.WORKOUT_COMPLETED,
				NotificationPayload.workoutCompleted(workout, "Legs", null));
		UUID skipped = send(client, coach, NotificationType.WORKOUT_SKIPPED,
				NotificationPayload.workoutSkipped(workout, "Legs"));
		UUID day = dayReviewed();

		for (UUID id : List.of(booked, planned, meals, posted, day)) {
			assertThat(available(client, id)).isTrue();
		}
		assertThat(available(coach, completed)).isTrue();
		assertThat(available(coach, skipped)).isTrue();

		for (String table : List.of("workout", "workout_plan", "meal_plan", "weekly_review")) {
			jdbc.sql("DELETE FROM " + table).update();
		}

		for (UUID id : List.of(booked, planned, meals, posted)) {
			assertThat(available(client, id)).isFalse();
		}
		assertThat(available(coach, completed)).isFalse();
		assertThat(available(coach, skipped)).isFalse();
		assertThat(available(client, day)).isTrue();
	}

	@Test
	void taskAssignedUnavailableWhenTaskGone() throws Exception {
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		UUID task = task();
		UUID assigned = send(coach, client, NotificationType.TASK_ASSIGNED,
				NotificationPayload.taskAssigned(task, "Measure", MONDAY));
		assertThat(available(client, assigned)).isTrue();

		jdbc.sql("DELETE FROM task").update();

		assertThat(available(client, assigned)).isFalse();
	}

	@Test
	void taskCompletedFollowsRelationship() throws Exception {
		CoachClient link = fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		UUID completed = send(client, coach, NotificationType.TASK_COMPLETED,
				NotificationPayload.taskCompleted(task(), "Measure"));
		assertThat(available(coach, completed)).isTrue();

		setStatus(link, RelationshipStatus.PAUSED);
		assertThat(available(coach, completed)).isTrue();

		setStatus(link, RelationshipStatus.ENDED);
		assertThat(available(coach, completed)).isFalse();

		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		jdbc.sql("DELETE FROM task").update();
		assertThat(available(coach, completed)).isFalse();
	}

	@Test
	void readEventsPublishedOnlyOnChange() throws Exception {
		UUID id = dayReviewed();

		submit(client, "/notifications/{id}/read", id).andExpect(status().isNoContent());
		assertThat(events.stream(NotificationsRead.class)).containsExactly(new NotificationsRead(client.getId()));

		submit(client, "/notifications/{id}/read", id).andExpect(status().isNoContent());
		submit(client, "/notifications/read-all").andExpect(status().isNoContent());
		assertThat(events.stream(NotificationsRead.class)).hasSize(1);

		dayReviewed();
		dayReviewed();
		submit(client, "/notifications/read-all").andExpect(status().isNoContent());
		assertThat(events.stream(NotificationsRead.class)).hasSize(2);
	}

	private UUID task() {
		return jdbc.sql("""
				INSERT INTO task (client_id, coach_id, title, status, created_at, updated_at)
				VALUES (?, ?, 'Measure', 'OPEN', now(), now()) RETURNING id
				""").params(client.getId(), coach.getId()).query(UUID.class).single();
	}

	private UUID booking() {
		return jdbc.sql("""
				INSERT INTO workout (coach_id, client_id, name, scheduled_date)
				VALUES (?, ?, 'Legs', ?) RETURNING id
				""").params(coach.getId(), client.getId(), MONDAY).query(UUID.class).single();
	}

	private void setStatus(CoachClient link, RelationshipStatus status) {
		CoachClient fresh = links.findById(link.getId()).orElseThrow();
		fresh.setStatus(status);
		if (status == RelationshipStatus.ENDED) {
			fresh.setEndedAt(clock.instant());
		}
		links.save(fresh);
	}

}
