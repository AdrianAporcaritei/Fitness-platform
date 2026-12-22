package com.anafitlab.backend.review;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.not;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Instant;
import java.util.Map;
import java.util.UUID;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.client.entity.CoachClient;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.client.repository.CoachClientRepository;
import com.anafitlab.backend.review.repository.WeeklyReviewRepository;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.MutableClock;
import com.anafitlab.backend.support.NotificationRows;
import com.anafitlab.backend.support.TestFixtures;
import com.jayway.jsonpath.JsonPath;

class WeeklyReviewsTest extends IntegrationTestBase {

	/** A Wednesday; the current week starts on Monday 2026-12-14. */
	private static final Instant NOW = Instant.parse("2026-12-16T12:00:00Z");

	private static final Instant LONG_AGO = Instant.parse("2026-11-01T10:00:00Z");

	@Autowired
	MockMvc mockMvc;

	@Autowired
	NotificationRows notifications;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	CoachClientRepository links;

	@Autowired
	WeeklyReviewRepository reviews;

	@Autowired
	MutableClock testClock;

	@Autowired
	JdbcTemplate jdbc;

	@BeforeEach
	void clockToMidDecember() {
		testClock.set(NOW);
	}

	private AppUser coach(String email, String firstName) {
		return fixtures.user(Role.COACH, UserStatus.ACTIVE, email, firstName, "Coach");
	}

	private AppUser client(String email) {
		return fixtures.user(Role.CLIENT, UserStatus.ACTIVE, email);
	}

	private CoachClient link(AppUser coach, AppUser client, RelationshipStatus status, Instant startedAt) {
		CoachClient link = fixtures.link(coach, client, status);
		link.setStartedAt(startedAt);
		return links.save(link);
	}

	private void changeStatus(CoachClient link, RelationshipStatus status) {
		link.setStatus(status);
		if (status == RelationshipStatus.ENDED) {
			link.setEndedAt(NOW);
		}
		links.save(link);
	}

	private static String body(String weekStart, int rating, String message) {
		return "{\"weekStart\":\"" + weekStart + "\",\"rating\":" + rating + ",\"message\":\"" + message + "\"}";
	}

	private static String update(int rating, String message) {
		return "{\"rating\":" + rating + ",\"message\":\"" + message + "\"}";
	}

	private ResultActions send(MockHttpServletRequestBuilder request, AppUser actor, String body) throws Exception {
		return mockMvc.perform(request.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor))
			.contentType(MediaType.APPLICATION_JSON)
			.content(body));
	}

	private ResultActions create(AppUser actor, UUID clientId, String body) throws Exception {
		return send(post("/api/v1/clients/{id}/weekly-reviews", clientId), actor, body);
	}

	private ResultActions list(AppUser actor, UUID clientId) throws Exception {
		return mockMvc.perform(get("/api/v1/clients/{id}/weekly-reviews", clientId)
			.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor)));
	}

	private ResultActions replace(AppUser actor, UUID clientId, String id, String body) throws Exception {
		return send(put("/api/v1/clients/{id}/weekly-reviews/{r}", clientId, id), actor, body);
	}

	private ResultActions remove(AppUser actor, UUID clientId, String id) throws Exception {
		return mockMvc.perform(delete("/api/v1/clients/{id}/weekly-reviews/{r}", clientId, id)
			.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor)));
	}

	private String createId(AppUser actor, UUID clientId, String body) throws Exception {
		String response = create(actor, clientId, body).andExpect(status().isCreated())
			.andReturn()
			.getResponse()
			.getContentAsString();
		return JsonPath.read(response, "$.id");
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
	void coachCreatesListsUpdatesDeletes() throws Exception {
		AppUser coach = coach("coach@example.com", "Ana");
		AppUser client = client("client@example.com");
		link(coach, client, RelationshipStatus.ACTIVE, LONG_AGO);

		String created = create(coach, client.getId(), body("2026-12-07", 4, "  Great week  "))
			.andExpect(status().isCreated())
			.andExpect(jsonPath("$.weekStart").value("2026-12-07"))
			.andExpect(jsonPath("$.rating").value(4))
			.andExpect(jsonPath("$.message").value("Great week"))
			.andExpect(jsonPath("$.canEdit").value(true))
			.andExpect(jsonPath("$.coach.id").value(coach.getId().toString()))
			.andExpect(jsonPath("$.coach.firstName").value("Ana"))
			.andExpect(jsonPath("$.createdAt").isNotEmpty())
			.andReturn()
			.getResponse()
			.getContentAsString();
		String id = JsonPath.read(created, "$.id");
		String updatedAt = JsonPath.read(created, "$.updatedAt");

		list(coach, client.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$.items", hasSize(1)))
			.andExpect(jsonPath("$.items[0].id").value(id))
			.andExpect(jsonPath("$.items[0].canEdit").value(true))
			.andExpect(jsonPath("$.page").value(0))
			.andExpect(jsonPath("$.size").value(20))
			.andExpect(jsonPath("$.totalItems").value(1))
			.andExpect(jsonPath("$.totalPages").value(1))
			.andExpect(jsonPath("$.currentWeekStart").value("2026-12-14"))
			// 2026-11-01 is a Sunday, so its week started on Monday 2026-10-26.
			.andExpect(jsonPath("$.firstWeekStart").value("2026-10-26"));

		replace(coach, client.getId(), id, update(2, " Better next time ")).andExpect(status().isOk())
			.andExpect(jsonPath("$.id").value(id))
			.andExpect(jsonPath("$.weekStart").value("2026-12-07"))
			.andExpect(jsonPath("$.rating").value(2))
			.andExpect(jsonPath("$.message").value("Better next time"))
			.andExpect(jsonPath("$.canEdit").value(true))
			.andExpect(jsonPath("$.updatedAt").value(not(updatedAt)));

		remove(coach, client.getId(), id).andExpect(status().isNoContent());
		list(coach, client.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$.items", hasSize(0)))
			.andExpect(jsonPath("$.totalItems").value(0));
	}

	@Test
	void pausedCoachReadsOnly() throws Exception {
		AppUser coach = coach("coach@example.com", "Ana");
		AppUser client = client("client@example.com");
		CoachClient link = link(coach, client, RelationshipStatus.ACTIVE, LONG_AGO);
		String id = createId(coach, client.getId(), body("2026-12-07", 4, "Good"));
		changeStatus(link, RelationshipStatus.PAUSED);

		list(coach, client.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$.items", hasSize(1)))
			.andExpect(jsonPath("$.items[0].canEdit").value(false))
			.andExpect(jsonPath("$.firstWeekStart").value("2026-10-26"));
		expectCode(create(coach, client.getId(), body("2026-12-14", 4, "Good")), 404, "CLIENT_NOT_FOUND");
		expectCode(replace(coach, client.getId(), id, update(3, "Changed")), 404, "CLIENT_NOT_FOUND");
		expectCode(remove(coach, client.getId(), id), 404, "CLIENT_NOT_FOUND");
	}

	@Test
	void endedCoachAndStrangersGet404() throws Exception {
		AppUser coach = coach("coach@example.com", "Ana");
		AppUser stranger = coach("stranger@example.com", "Ion");
		AppUser admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "admin@example.com");
		AppUser client = client("client@example.com");
		CoachClient link = link(coach, client, RelationshipStatus.ACTIVE, LONG_AGO);
		createId(coach, client.getId(), body("2026-12-07", 4, "Good"));
		changeStatus(link, RelationshipStatus.ENDED);

		expectCode(list(coach, client.getId()), 404, "CLIENT_NOT_FOUND");
		expectCode(list(stranger, client.getId()), 404, "CLIENT_NOT_FOUND");
		expectCode(list(admin, client.getId()), 404, "CLIENT_NOT_FOUND");
		expectCode(create(admin, client.getId(), body("2026-12-14", 4, "Good")), 404, "CLIENT_NOT_FOUND");
	}

	@Test
	void clientReadsOwnAndCannotWrite() throws Exception {
		AppUser coach = coach("coach@example.com", "Ana");
		AppUser client = client("client@example.com");
		AppUser other = client("other@example.com");
		CoachClient link = link(coach, client, RelationshipStatus.ACTIVE, LONG_AGO);
		String id = createId(coach, client.getId(), body("2026-12-07", 5, "Excellent"));

		list(client, client.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$.items", hasSize(1)))
			.andExpect(jsonPath("$.items[0].canEdit").value(false))
			.andExpect(jsonPath("$.items[0].coach.firstName").value("Ana"));
		expectCode(create(client, client.getId(), body("2026-12-14", 5, "Me")), 404, "CLIENT_NOT_FOUND");
		expectCode(replace(client, client.getId(), id, update(1, "Me")), 404, "CLIENT_NOT_FOUND");
		expectCode(remove(client, client.getId(), id), 404, "CLIENT_NOT_FOUND");
		expectCode(list(other, client.getId()), 404, "CLIENT_NOT_FOUND");

		changeStatus(link, RelationshipStatus.ENDED);
		list(client, client.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$.items", hasSize(1)))
			.andExpect(jsonPath("$.items[0].canEdit").value(false))
			.andExpect(jsonPath("$.currentWeekStart").value("2026-12-14"))
			.andExpect(jsonPath("$.firstWeekStart").value(nullValue()));
	}

	@Test
	void newCoachSeesButCannotEditOldReview() throws Exception {
		AppUser oldCoach = coach("old@example.com", "Ana");
		AppUser newCoach = coach("new@example.com", "Ion");
		AppUser client = client("client@example.com");
		CoachClient oldLink = link(oldCoach, client, RelationshipStatus.ACTIVE, LONG_AGO);
		String oldId = createId(oldCoach, client.getId(), body("2026-12-07", 4, "From Ana"));
		changeStatus(oldLink, RelationshipStatus.ENDED);
		link(newCoach, client, RelationshipStatus.ACTIVE, Instant.parse("2026-12-09T10:00:00Z"));

		list(newCoach, client.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$.items", hasSize(1)))
			.andExpect(jsonPath("$.items[0].coach.firstName").value("Ana"))
			.andExpect(jsonPath("$.items[0].canEdit").value(false))
			.andExpect(jsonPath("$.firstWeekStart").value("2026-12-07"));
		expectCode(replace(newCoach, client.getId(), oldId, update(1, "Mine")), 404, "WEEKLY_REVIEW_NOT_FOUND");
		expectCode(remove(newCoach, client.getId(), oldId), 404, "WEEKLY_REVIEW_NOT_FOUND");

		String newId = createId(newCoach, client.getId(), body("2026-12-07", 3, "From Ion"));
		assertThat(newId).isNotEqualTo(oldId);
		list(newCoach, client.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$.items", hasSize(2)))
			.andExpect(jsonPath("$.items[0].id").value(newId))
			.andExpect(jsonPath("$.items[0].canEdit").value(true))
			.andExpect(jsonPath("$.items[1].id").value(oldId))
			.andExpect(jsonPath("$.items[1].canEdit").value(false));
	}

	@Test
	void weekRulesEnforced() throws Exception {
		AppUser coach = coach("coach@example.com", "Ana");
		AppUser client = client("client@example.com");
		link(coach, client, RelationshipStatus.ACTIVE, LONG_AGO);

		expectCode(create(coach, client.getId(), body("2026-12-15", 4, "Tuesday")), 400, "WEEK_NOT_MONDAY");
		expectCode(create(coach, client.getId(), body("2026-12-21", 4, "Next week")), 400, "WEEK_IN_FUTURE");
		create(coach, client.getId(), body("2026-12-14", 4, "This week")).andExpect(status().isCreated());
	}

	@Test
	void weekBeforeRelationshipRejected() throws Exception {
		AppUser coach = coach("coach@example.com", "Ana");
		AppUser client = client("client@example.com");
		// Wednesday 2026-12-02: that week started on Monday 2026-11-30.
		link(coach, client, RelationshipStatus.ACTIVE, Instant.parse("2026-12-02T10:00:00Z"));

		create(coach, client.getId(), body("2026-11-30", 4, "First week")).andExpect(status().isCreated());
		expectCode(create(coach, client.getId(), body("2026-11-23", 4, "Before")), 400, "WEEK_BEFORE_RELATIONSHIP");
		list(coach, client.getId()).andExpect(jsonPath("$.firstWeekStart").value("2026-11-30"));
	}

	@Test
	void weekUsesClientZone() throws Exception {
		AppUser coach = coach("coach@example.com", "Ana");
		AppUser client = client("client@example.com");
		jdbc.update("UPDATE app_user SET timezone = 'Pacific/Auckland' WHERE id = ?", client.getId());
		link(coach, client, RelationshipStatus.ACTIVE, LONG_AGO);
		// Sunday 20:00 UTC is Monday 09:00 on 2026-12-21 in Auckland (UTC+13).
		testClock.set(Instant.parse("2026-12-20T20:00:00Z"));

		create(coach, client.getId(), body("2026-12-21", 4, "Auckland week")).andExpect(status().isCreated());
		expectCode(create(coach, client.getId(), body("2026-12-28", 4, "Next")), 400, "WEEK_IN_FUTURE");
		list(coach, client.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$.currentWeekStart").value("2026-12-21"));
	}

	@Test
	void duplicateIs409WithExistingId() throws Exception {
		AppUser coach = coach("coach@example.com", "Ana");
		AppUser client = client("client@example.com");
		link(coach, client, RelationshipStatus.ACTIVE, LONG_AGO);
		String id = createId(coach, client.getId(), body("2026-12-07", 4, "First"));

		create(coach, client.getId(), body("2026-12-07", 2, "Second")).andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("WEEKLY_REVIEW_EXISTS"))
			.andExpect(jsonPath("$.existingId").value(id))
			.andExpect(jsonPath("$.detail").isNotEmpty());
		assertThat(reviews.count()).isEqualTo(1);
	}

	@Test
	void messageTrimmedAndBounded() throws Exception {
		AppUser coach = coach("coach@example.com", "Ana");
		AppUser client = client("client@example.com");
		link(coach, client, RelationshipStatus.ACTIVE, LONG_AGO);
		String max = "x".repeat(2000);

		expectField(create(coach, client.getId(), body("2026-12-07", 4, "   ")), "message", "REQUIRED");
		expectField(create(coach, client.getId(), "{\"weekStart\":\"2026-12-07\",\"rating\":4}"), "message",
				"REQUIRED");
		expectField(create(coach, client.getId(), body("2026-12-07", 4, " " + max + "y ")), "message", "TOO_LONG");
		expectField(create(coach, client.getId(), body("2026-12-07", 0, "Ok")), "rating", "OUT_OF_RANGE");
		expectField(create(coach, client.getId(), body("2026-12-07", 6, "Ok")), "rating", "OUT_OF_RANGE");
		expectField(create(coach, client.getId(), "{\"weekStart\":\"2026-12-07\",\"message\":\"Ok\"}"), "rating",
				"REQUIRED");
		expectField(create(coach, client.getId(), "{\"rating\":4,\"message\":\"Ok\"}"), "weekStart", "REQUIRED");

		String id = createId(coach, client.getId(), body("2026-12-07", 4, "  " + max + "  "));
		list(coach, client.getId()).andExpect(jsonPath("$.items[0].message").value(max));

		expectField(replace(coach, client.getId(), id, update(4, "  ")), "message", "REQUIRED");
		expectField(replace(coach, client.getId(), id, update(4, max + "y")), "message", "TOO_LONG");
		expectField(replace(coach, client.getId(), id, update(0, "Ok")), "rating", "OUT_OF_RANGE");
		expectField(replace(coach, client.getId(), id, update(6, "Ok")), "rating", "OUT_OF_RANGE");

		// The limit counts characters (code points), like the DB's char_length.
		String emoji = "😀".repeat(2000);
		replace(coach, client.getId(), id, update(4, emoji)).andExpect(status().isOk());
		expectField(replace(coach, client.getId(), id, update(4, emoji + "😀")), "message", "TOO_LONG");
	}

	@Test
	void otherCoachesReviewNotFoundForWrite() throws Exception {
		AppUser coach = coach("coach@example.com", "Ana");
		AppUser other = coach("other@example.com", "Ion");
		AppUser client = client("client@example.com");
		AppUser secondClient = client("second@example.com");
		AppUser othersClient = client("third@example.com");
		link(coach, client, RelationshipStatus.ACTIVE, LONG_AGO);
		link(coach, secondClient, RelationshipStatus.ACTIVE, LONG_AGO);
		link(other, othersClient, RelationshipStatus.ACTIVE, LONG_AGO);
		String id = createId(coach, client.getId(), body("2026-12-07", 4, "Good"));

		expectCode(replace(other, othersClient.getId(), id, update(1, "Mine")), 404, "WEEKLY_REVIEW_NOT_FOUND");
		expectCode(remove(other, othersClient.getId(), id), 404, "WEEKLY_REVIEW_NOT_FOUND");
		expectCode(replace(coach, secondClient.getId(), id, update(1, "Wrong client")), 404,
				"WEEKLY_REVIEW_NOT_FOUND");
		expectCode(remove(coach, secondClient.getId(), id), 404, "WEEKLY_REVIEW_NOT_FOUND");
		expectCode(replace(coach, client.getId(), UUID.randomUUID().toString(), update(1, "Missing")), 404,
				"WEEKLY_REVIEW_NOT_FOUND");
		assertThat(reviews.count()).isEqualTo(1);
	}

	@Test
	void pagedNewestWeekFirst() throws Exception {
		AppUser coach = coach("coach@example.com", "Ana");
		AppUser client = client("client@example.com");
		link(coach, client, RelationshipStatus.ACTIVE, LONG_AGO);
		createId(coach, client.getId(), body("2026-11-30", 3, "Oldest"));
		createId(coach, client.getId(), body("2026-12-14", 5, "Newest"));
		createId(coach, client.getId(), body("2026-12-07", 4, "Middle"));

		mockMvc.perform(get("/api/v1/clients/{id}/weekly-reviews", client.getId()).param("size", "2")
			.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(coach)))
			.andExpect(status().isOk())
			.andExpect(jsonPath("$.items", hasSize(2)))
			.andExpect(jsonPath("$.items[0].weekStart").value("2026-12-14"))
			.andExpect(jsonPath("$.items[1].weekStart").value("2026-12-07"))
			.andExpect(jsonPath("$.page").value(0))
			.andExpect(jsonPath("$.size").value(2))
			.andExpect(jsonPath("$.totalItems").value(3))
			.andExpect(jsonPath("$.totalPages").value(2));
		mockMvc.perform(get("/api/v1/clients/{id}/weekly-reviews", client.getId()).param("size", "2")
			.param("page", "1")
			.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(coach)))
			.andExpect(status().isOk())
			.andExpect(jsonPath("$.items", hasSize(1)))
			.andExpect(jsonPath("$.items[0].weekStart").value("2026-11-30"));
		mockMvc.perform(get("/api/v1/clients/{id}/weekly-reviews", client.getId()).param("size", "101")
			.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(coach)))
			.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("VALIDATION_FAILED"));
		mockMvc.perform(get("/api/v1/clients/{id}/weekly-reviews", client.getId()).param("page", "-1")
			.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(coach)))
			.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("VALIDATION_FAILED"));
	}

	@Test
	void deletedClientCascades() throws Exception {
		AppUser coach = coach("coach@example.com", "Ana");
		AppUser client = client("client@example.com");
		link(coach, client, RelationshipStatus.ACTIVE, LONG_AGO);
		createId(coach, client.getId(), body("2026-12-07", 4, "Good"));
		createId(coach, client.getId(), body("2026-12-14", 4, "Good"));
		assertThat(reviews.count()).isEqualTo(2);

		fixtures.delete(client);

		assertThat(reviews.count()).isZero();
	}

	// ---- notifications

	@Test
	void createNotifiesClient() throws Exception {
		AppUser coach = coach("coach@example.com", "Ana");
		AppUser client = client("client@example.com");
		link(coach, client, RelationshipStatus.ACTIVE, LONG_AGO);

		String id = createId(coach, client.getId(), body("2026-12-07", 4, "Good"));

		assertThat(notifications.forUser(client.getId())).singleElement().satisfies(row -> {
			assertThat(row.get("type")).isEqualTo("WEEKLY_REVIEW_POSTED");
			assertThat(row.get("related_user_id")).isEqualTo(coach.getId());
			assertThat(row.get("payload")).isEqualTo(Map.of("reviewId", id, "weekStart", "2026-12-07"));
		});
		assertThat(notifications.forUser(coach.getId())).isEmpty();
	}

	@Test
	void updateWritesNothing() throws Exception {
		AppUser coach = coach("coach@example.com", "Ana");
		AppUser client = client("client@example.com");
		link(coach, client, RelationshipStatus.ACTIVE, LONG_AGO);
		String id = createId(coach, client.getId(), body("2026-12-07", 4, "Good"));
		var before = notifications.forUser(client.getId());

		replace(coach, client.getId(), id, update(2, "Changed")).andExpect(status().isOk());

		assertThat(notifications.forUser(client.getId())).hasSize(1).isEqualTo(before);
	}

	@Test
	void duplicateWeeklyReviewWritesNothingNew() throws Exception {
		AppUser coach = coach("coach@example.com", "Ana");
		AppUser client = client("client@example.com");
		link(coach, client, RelationshipStatus.ACTIVE, LONG_AGO);
		createId(coach, client.getId(), body("2026-12-07", 4, "First"));

		expectCode(create(coach, client.getId(), body("2026-12-07", 2, "Second")), 409, "WEEKLY_REVIEW_EXISTS");

		assertThat(notifications.forUser(client.getId())).hasSize(1);
	}

}
