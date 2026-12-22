package com.anafitlab.backend.review;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.client.entity.CoachClient;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.client.repository.CoachClientRepository;
import com.anafitlab.backend.review.repository.NutritionDayReviewRepository;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.MutableClock;
import com.anafitlab.backend.support.NotificationRows;
import com.anafitlab.backend.support.TestFixtures;
import com.jayway.jsonpath.JsonPath;

class NutritionDayReviewsTest extends IntegrationTestBase {

	/** Wednesday 2026-12-16 in UTC. */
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
	NutritionDayReviewRepository reviews;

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

	private static String body(String verdict, String message) {
		return "{\"verdict\":\"" + verdict + "\",\"message\":\"" + message + "\"}";
	}

	private ResultActions set(AppUser actor, UUID clientId, String day, String body) throws Exception {
		return mockMvc.perform(put("/api/v1/clients/{id}/nutrition-day-reviews/{date}", clientId, day)
			.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor))
			.contentType(MediaType.APPLICATION_JSON)
			.content(body));
	}

	private ResultActions list(AppUser actor, UUID clientId, String day) throws Exception {
		return mockMvc.perform(get("/api/v1/clients/{id}/nutrition-day-reviews", clientId).param("date", day)
			.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor)));
	}

	private ResultActions remove(AppUser actor, UUID clientId, String day) throws Exception {
		return mockMvc.perform(delete("/api/v1/clients/{id}/nutrition-day-reviews/{date}", clientId, day)
			.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor)));
	}

	private String setId(AppUser actor, UUID clientId, String day, String body) throws Exception {
		String response = set(actor, clientId, day, body).andExpect(status().isOk())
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
	void coachSetsReadsReplacesDeletes() throws Exception {
		AppUser coach = coach("coach@example.com", "Ana");
		AppUser client = client("client@example.com");
		link(coach, client, RelationshipStatus.ACTIVE, LONG_AGO);

		String saved = set(coach, client.getId(), "2026-12-15", body("ON_TRACK", "  Well done  "))
			.andExpect(status().isOk())
			.andExpect(jsonPath("$.day").value("2026-12-15"))
			.andExpect(jsonPath("$.verdict").value("ON_TRACK"))
			.andExpect(jsonPath("$.message").value("Well done"))
			.andExpect(jsonPath("$.canEdit").value(true))
			.andExpect(jsonPath("$.coach.id").value(coach.getId().toString()))
			.andExpect(jsonPath("$.coach.firstName").value("Ana"))
			.andExpect(jsonPath("$.createdAt").isNotEmpty())
			.andExpect(jsonPath("$.updatedAt").isNotEmpty())
			.andReturn()
			.getResponse()
			.getContentAsString();
		String id = JsonPath.read(saved, "$.id");

		list(coach, client.getId(), "2026-12-15").andExpect(status().isOk())
			.andExpect(jsonPath("$.date").value("2026-12-15"))
			.andExpect(jsonPath("$.canWrite").value(true))
			.andExpect(jsonPath("$.items", hasSize(1)))
			.andExpect(jsonPath("$.items[0].id").value(id))
			.andExpect(jsonPath("$.items[0].verdict").value("ON_TRACK"))
			.andExpect(jsonPath("$.items[0].canEdit").value(true));
		list(coach, client.getId(), "2026-12-14").andExpect(status().isOk())
			.andExpect(jsonPath("$.items", hasSize(0)));

		remove(coach, client.getId(), "2026-12-15").andExpect(status().isNoContent());
		list(coach, client.getId(), "2026-12-15").andExpect(status().isOk())
			.andExpect(jsonPath("$.items", hasSize(0)))
			.andExpect(jsonPath("$.canWrite").value(true));
		expectCode(remove(coach, client.getId(), "2026-12-15"), 404, "NUTRITION_DAY_REVIEW_NOT_FOUND");
	}

	@Test
	void putReplacesOwnReview() throws Exception {
		AppUser coach = coach("coach@example.com", "Ana");
		AppUser client = client("client@example.com");
		link(coach, client, RelationshipStatus.ACTIVE, LONG_AGO);
		String id = setId(coach, client.getId(), "2026-12-15", body("ON_TRACK", "Good"));

		set(coach, client.getId(), "2026-12-15", body("OFF_TRACK", "   ")).andExpect(status().isOk())
			.andExpect(jsonPath("$.id").value(id))
			.andExpect(jsonPath("$.verdict").value("OFF_TRACK"))
			.andExpect(jsonPath("$.message").value(nullValue()));

		assertThat(reviews.count()).isEqualTo(1);
		list(coach, client.getId(), "2026-12-15").andExpect(jsonPath("$.items", hasSize(1)))
			.andExpect(jsonPath("$.items[0].verdict").value("OFF_TRACK"))
			.andExpect(jsonPath("$.items[0].message").value(nullValue()));
	}

	@Test
	void concurrentPutsLeaveOneRow() throws Exception {
		AppUser coach = coach("coach@example.com", "Ana");
		AppUser client = client("client@example.com");
		link(coach, client, RelationshipStatus.ACTIVE, LONG_AGO);
		int threads = 8;
		CountDownLatch start = new CountDownLatch(1);
		ExecutorService pool = Executors.newFixedThreadPool(threads);
		try {
			List<Future<Integer>> results = new ArrayList<>();
			for (int i = 0; i < threads; i++) {
				String note = "Note " + i;
				results.add(pool.submit(() -> {
					start.await();
					return set(coach, client.getId(), "2026-12-15", body("PARTLY", note)).andReturn()
						.getResponse()
						.getStatus();
				}));
			}
			start.countDown();
			for (Future<Integer> result : results) {
				assertThat(result.get(30, TimeUnit.SECONDS)).isEqualTo(200);
			}
		}
		finally {
			pool.shutdownNow();
		}
		assertThat(reviews.count()).isEqualTo(1);
		assertThat(notifications.forUser(client.getId())).hasSize(1);
	}

	@Test
	void pausedCoachReadsOnly() throws Exception {
		AppUser coach = coach("coach@example.com", "Ana");
		AppUser client = client("client@example.com");
		CoachClient link = link(coach, client, RelationshipStatus.ACTIVE, LONG_AGO);
		setId(coach, client.getId(), "2026-12-15", body("PARTLY", "Some"));
		changeStatus(link, RelationshipStatus.PAUSED);

		list(coach, client.getId(), "2026-12-15").andExpect(status().isOk())
			.andExpect(jsonPath("$.canWrite").value(false))
			.andExpect(jsonPath("$.items", hasSize(1)))
			.andExpect(jsonPath("$.items[0].canEdit").value(false));
		expectCode(set(coach, client.getId(), "2026-12-15", body("ON_TRACK", "x")), 404, "CLIENT_NOT_FOUND");
		expectCode(remove(coach, client.getId(), "2026-12-15"), 404, "CLIENT_NOT_FOUND");
		assertThat(reviews.count()).isEqualTo(1);
	}

	@Test
	void endedCoachStrangerAdminGet404() throws Exception {
		AppUser coach = coach("coach@example.com", "Ana");
		AppUser stranger = coach("stranger@example.com", "Ion");
		AppUser admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "admin@example.com");
		AppUser client = client("client@example.com");
		CoachClient link = link(coach, client, RelationshipStatus.ACTIVE, LONG_AGO);
		setId(coach, client.getId(), "2026-12-15", body("ON_TRACK", "Good"));
		changeStatus(link, RelationshipStatus.ENDED);

		expectCode(list(coach, client.getId(), "2026-12-15"), 404, "CLIENT_NOT_FOUND");
		expectCode(list(stranger, client.getId(), "2026-12-15"), 404, "CLIENT_NOT_FOUND");
		expectCode(list(admin, client.getId(), "2026-12-15"), 404, "CLIENT_NOT_FOUND");
		expectCode(set(coach, client.getId(), "2026-12-15", body("ON_TRACK", "x")), 404, "CLIENT_NOT_FOUND");
		expectCode(set(stranger, client.getId(), "2026-12-15", body("ON_TRACK", "x")), 404, "CLIENT_NOT_FOUND");
		expectCode(set(admin, client.getId(), "2026-12-15", body("ON_TRACK", "x")), 404, "CLIENT_NOT_FOUND");
		expectCode(remove(coach, client.getId(), "2026-12-15"), 404, "CLIENT_NOT_FOUND");
		expectCode(remove(admin, client.getId(), "2026-12-15"), 404, "CLIENT_NOT_FOUND");
		assertThat(reviews.count()).isEqualTo(1);
	}

	@Test
	void clientReadsOwnAndCannotWrite() throws Exception {
		AppUser coach = coach("coach@example.com", "Ana");
		AppUser client = client("client@example.com");
		AppUser other = client("other@example.com");
		CoachClient link = link(coach, client, RelationshipStatus.ACTIVE, LONG_AGO);
		setId(coach, client.getId(), "2026-12-15", body("ON_TRACK", "Good"));

		list(client, client.getId(), "2026-12-15").andExpect(status().isOk())
			.andExpect(jsonPath("$.canWrite").value(false))
			.andExpect(jsonPath("$.items", hasSize(1)))
			.andExpect(jsonPath("$.items[0].canEdit").value(false))
			.andExpect(jsonPath("$.items[0].coach.firstName").value("Ana"));
		expectCode(set(client, client.getId(), "2026-12-15", body("OFF_TRACK", "Me")), 404, "CLIENT_NOT_FOUND");
		expectCode(remove(client, client.getId(), "2026-12-15"), 404, "CLIENT_NOT_FOUND");
		expectCode(list(other, client.getId(), "2026-12-15"), 404, "CLIENT_NOT_FOUND");

		changeStatus(link, RelationshipStatus.ENDED);
		list(client, client.getId(), "2026-12-15").andExpect(status().isOk())
			.andExpect(jsonPath("$.canWrite").value(false))
			.andExpect(jsonPath("$.items", hasSize(1)))
			.andExpect(jsonPath("$.items[0].canEdit").value(false));
	}

	@Test
	void newCoachAddsOwnBesideOld() throws Exception {
		AppUser oldCoach = coach("old@example.com", "Ana");
		AppUser newCoach = coach("new@example.com", "Ion");
		AppUser client = client("client@example.com");
		CoachClient oldLink = link(oldCoach, client, RelationshipStatus.ACTIVE, LONG_AGO);
		String oldId = setId(oldCoach, client.getId(), "2026-12-15", body("PARTLY", "From Ana"));
		changeStatus(oldLink, RelationshipStatus.ENDED);
		link(newCoach, client, RelationshipStatus.ACTIVE, Instant.parse("2026-12-14T10:00:00Z"));

		list(newCoach, client.getId(), "2026-12-15").andExpect(status().isOk())
			.andExpect(jsonPath("$.canWrite").value(true))
			.andExpect(jsonPath("$.items", hasSize(1)))
			.andExpect(jsonPath("$.items[0].coach.firstName").value("Ana"))
			.andExpect(jsonPath("$.items[0].canEdit").value(false));
		expectCode(remove(newCoach, client.getId(), "2026-12-15"), 404, "NUTRITION_DAY_REVIEW_NOT_FOUND");

		String newId = setId(newCoach, client.getId(), "2026-12-15", body("ON_TRACK", "From Ion"));
		assertThat(newId).isNotEqualTo(oldId);
		list(newCoach, client.getId(), "2026-12-15").andExpect(status().isOk())
			.andExpect(jsonPath("$.items", hasSize(2)))
			.andExpect(jsonPath("$.items[0].id").value(oldId))
			.andExpect(jsonPath("$.items[0].message").value("From Ana"))
			.andExpect(jsonPath("$.items[0].canEdit").value(false))
			.andExpect(jsonPath("$.items[1].id").value(newId))
			.andExpect(jsonPath("$.items[1].canEdit").value(true));

		remove(newCoach, client.getId(), "2026-12-15").andExpect(status().isNoContent());
		list(newCoach, client.getId(), "2026-12-15").andExpect(status().isOk())
			.andExpect(jsonPath("$.items", hasSize(1)))
			.andExpect(jsonPath("$.items[0].id").value(oldId));
	}

	@Test
	void dayRulesEnforced() throws Exception {
		AppUser coach = coach("coach@example.com", "Ana");
		AppUser client = client("client@example.com");
		link(coach, client, RelationshipStatus.ACTIVE, Instant.parse("2026-12-02T10:00:00Z"));

		expectCode(set(coach, client.getId(), "2026-12-17", body("ON_TRACK", "Tomorrow")), 400, "DAY_IN_FUTURE");
		list(coach, client.getId(), "2026-12-17").andExpect(status().isOk())
			.andExpect(jsonPath("$.canWrite").value(false));
		expectCode(set(coach, client.getId(), "2026-12-01", body("ON_TRACK", "Before")), 400,
				"DAY_BEFORE_RELATIONSHIP");
		list(coach, client.getId(), "2026-12-01").andExpect(status().isOk())
			.andExpect(jsonPath("$.canWrite").value(false));
		set(coach, client.getId(), "2026-12-02", body("ON_TRACK", "First day")).andExpect(status().isOk());
		set(coach, client.getId(), "2026-12-16", body("ON_TRACK", "Today")).andExpect(status().isOk());
		assertThat(reviews.count()).isEqualTo(2);

		expectCode(set(coach, client.getId(), "not-a-date", body("ON_TRACK", "x")), 400, "MALFORMED_REQUEST");
		expectCode(list(coach, client.getId(), "2026-13-01"), 400, "MALFORMED_REQUEST");
		expectCode(mockMvc.perform(get("/api/v1/clients/{id}/nutrition-day-reviews", client.getId())
			.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(coach))), 400, "MALFORMED_REQUEST");
	}

	@Test
	void dayUsesClientZone() throws Exception {
		AppUser coach = coach("coach@example.com", "Ana");
		AppUser client = client("client@example.com");
		jdbc.update("UPDATE app_user SET timezone = 'Pacific/Auckland' WHERE id = ?", client.getId());
		link(coach, client, RelationshipStatus.ACTIVE, LONG_AGO);
		// Sunday 20:00 UTC is Monday 09:00 on 2026-12-21 in Auckland (UTC+13).
		testClock.set(Instant.parse("2026-12-20T20:00:00Z"));

		set(coach, client.getId(), "2026-12-21", body("ON_TRACK", "Auckland Monday")).andExpect(status().isOk());
		expectCode(set(coach, client.getId(), "2026-12-22", body("ON_TRACK", "Tuesday")), 400, "DAY_IN_FUTURE");
		list(coach, client.getId(), "2026-12-21").andExpect(jsonPath("$.canWrite").value(true));
	}

	@Test
	void messageOptionalTrimmedAndBounded() throws Exception {
		AppUser coach = coach("coach@example.com", "Ana");
		AppUser client = client("client@example.com");
		link(coach, client, RelationshipStatus.ACTIVE, LONG_AGO);

		set(coach, client.getId(), "2026-12-10", "{\"verdict\":\"PARTLY\"}").andExpect(status().isOk())
			.andExpect(jsonPath("$.message").value(nullValue()));
		set(coach, client.getId(), "2026-12-11", "{\"verdict\":\"PARTLY\",\"message\":null}")
			.andExpect(status().isOk())
			.andExpect(jsonPath("$.message").value(nullValue()));
		set(coach, client.getId(), "2026-12-12", body("PARTLY", "   ")).andExpect(status().isOk())
			.andExpect(jsonPath("$.message").value(nullValue()));

		// The limit counts characters (code points), like the DB's char_length.
		String emoji = "😀".repeat(2000);
		set(coach, client.getId(), "2026-12-13", body("ON_TRACK", " " + emoji + " ")).andExpect(status().isOk())
			.andExpect(jsonPath("$.message").value(emoji));
		expectField(set(coach, client.getId(), "2026-12-14", body("ON_TRACK", emoji + "😀")), "message", "TOO_LONG");

		expectField(set(coach, client.getId(), "2026-12-14", "{\"message\":\"Ok\"}"), "verdict", "REQUIRED");
		expectCode(set(coach, client.getId(), "2026-12-14", body("GREAT", "Ok")), 400, "MALFORMED_REQUEST");
		assertThat(reviews.count()).isEqualTo(4);
	}

	@Test
	void deletedClientCascades() throws Exception {
		AppUser coach = coach("coach@example.com", "Ana");
		AppUser client = client("client@example.com");
		link(coach, client, RelationshipStatus.ACTIVE, LONG_AGO);
		setId(coach, client.getId(), "2026-12-14", body("ON_TRACK", "Good"));
		setId(coach, client.getId(), "2026-12-15", body("OFF_TRACK", "Bad"));
		assertThat(reviews.count()).isEqualTo(2);

		fixtures.delete(client);

		assertThat(reviews.count()).isZero();
	}

	// ---- notifications

	@Test
	void daySetNotifiesClient() throws Exception {
		AppUser coach = coach("coach@example.com", "Ana");
		AppUser client = client("client@example.com");
		link(coach, client, RelationshipStatus.ACTIVE, LONG_AGO);

		setId(coach, client.getId(), "2026-12-15", body("ON_TRACK", "Good"));

		assertThat(notifications.forUser(client.getId())).singleElement().satisfies(row -> {
			assertThat(row.get("type")).isEqualTo("NUTRITION_DAY_REVIEWED");
			assertThat(row.get("related_user_id")).isEqualTo(coach.getId());
			assertThat(row.get("payload")).isEqualTo(Map.of("date", "2026-12-15"));
			assertThat(row.get("read_at")).isNull();
		});
		assertThat(notifications.forUser(coach.getId())).isEmpty();
	}

	@Test
	void daySetTwiceGivesOneUnreadRow() throws Exception {
		AppUser coach = coach("coach@example.com", "Ana");
		AppUser client = client("client@example.com");
		link(coach, client, RelationshipStatus.ACTIVE, LONG_AGO);
		setId(coach, client.getId(), "2026-12-15", body("ON_TRACK", "Good"));
		jdbc.update("UPDATE notification SET read_at = now() WHERE user_id = ?", client.getId());

		setId(coach, client.getId(), "2026-12-15", body("OFF_TRACK", "Changed"));

		assertThat(notifications.forUser(client.getId())).singleElement()
			.satisfies(row -> assertThat(row.get("read_at")).isNull());
	}

	@Test
	void dayDeleteWritesNothing() throws Exception {
		AppUser coach = coach("coach@example.com", "Ana");
		AppUser client = client("client@example.com");
		link(coach, client, RelationshipStatus.ACTIVE, LONG_AGO);
		setId(coach, client.getId(), "2026-12-15", body("ON_TRACK", "Good"));
		var before = notifications.forUser(client.getId());

		remove(coach, client.getId(), "2026-12-15").andExpect(status().isNoContent());

		assertThat(notifications.forUser(client.getId())).hasSize(1).isEqualTo(before);
	}

}
