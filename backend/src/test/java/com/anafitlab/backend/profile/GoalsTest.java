package com.anafitlab.backend.profile;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Duration;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.client.entity.CoachClient;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.client.repository.CoachClientRepository;
import com.anafitlab.backend.support.AuditRows;
import com.anafitlab.backend.support.AuditRows.AuditRow;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.MutableClock;
import com.anafitlab.backend.support.TestFixtures;
import com.anafitlab.backend.support.TestSupportConfig;
import com.jayway.jsonpath.JsonPath;

class GoalsTest extends IntegrationTestBase {

	@Autowired
	MockMvc mockMvc;

	@Autowired
	AuditRows auditRows;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	CoachClientRepository links;

	@Autowired
	MutableClock testClock;

	private void changeStatus(CoachClient link, RelationshipStatus status) {
		link.setStatus(status);
		if (status == RelationshipStatus.ENDED) {
			link.setEndedAt(TestSupportConfig.START);
		}
		links.save(link);
	}

	private AppUser coach(String email) {
		return fixtures.user(Role.COACH, UserStatus.ACTIVE, email);
	}

	private AppUser client(String email) {
		return fixtures.user(Role.CLIENT, UserStatus.ACTIVE, email);
	}

	/** Raw JSON from field fragments such as {@code "\"type\":\"CUSTOM\""}. */
	private static String json(String... fields) {
		return "{" + String.join(",", fields) + "}";
	}

	private static String type(String type) {
		return "\"type\":\"" + type + "\"";
	}

	private static String simple(String type) {
		return json(type(type));
	}

	private static String custom(String description) {
		return json(type("CUSTOM"), "\"description\":\"" + description + "\"");
	}

	private static String measured(String type, String start, String target, String unit) {
		return json(type(type), "\"startValue\":" + start, "\"targetValue\":" + target,
				"\"unit\":" + (unit == null ? "null" : "\"" + unit + "\""));
	}

	private ResultActions send(MockHttpServletRequestBuilder request, AppUser actor, String body) throws Exception {
		return mockMvc.perform(request.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor))
			.contentType(MediaType.APPLICATION_JSON)
			.content(body));
	}

	private ResultActions create(AppUser actor, UUID clientId, String body) throws Exception {
		return send(post("/api/v1/clients/{id}/goals", clientId), actor, body);
	}

	private ResultActions list(AppUser actor, UUID clientId) throws Exception {
		return mockMvc.perform(
				get("/api/v1/clients/{id}/goals", clientId).header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor)));
	}

	private ResultActions replace(AppUser actor, UUID clientId, String goalId, String body) throws Exception {
		return send(put("/api/v1/clients/{id}/goals/{g}", clientId, goalId), actor, body);
	}

	private ResultActions close(AppUser actor, UUID clientId, String goalId, String status) throws Exception {
		return send(patch("/api/v1/clients/{id}/goals/{g}", clientId, goalId), actor,
				"{\"status\":\"" + status + "\"}");
	}

	private String createId(AppUser actor, UUID clientId) throws Exception {
		String response = create(actor, clientId, simple("WEIGHT_LOSS")).andExpect(status().isCreated())
			.andReturn()
			.getResponse()
			.getContentAsString();
		return JsonPath.read(response, "$.id");
	}

	private void expectField(ResultActions result, String field, String code) throws Exception {
		result.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("VALIDATION_FAILED"))
			.andExpect(jsonPath("$.errors[0].field").value(field))
			.andExpect(jsonPath("$.errors[0].code").value(code));
	}

	@Test
	void createByClientAndCoach() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		create(client, client.getId(), simple("MUSCLE_GAIN")).andExpect(status().isCreated())
			.andExpect(jsonPath("$.status").value("ACTIVE"))
			.andExpect(jsonPath("$.setBy.id").value(client.getId().toString()))
			.andExpect(jsonPath("$.setBy.role").value("CLIENT"))
			.andExpect(jsonPath("$.closedAt").value(nullValue()))
			.andExpect(jsonPath("$.canEdit").value(true))
			.andExpect(jsonPath("$.canChangeStatus").value(true));
		create(coach, client.getId(), measured("WEIGHT_LOSS", "90.5", "80", "KG")).andExpect(status().isCreated())
			.andExpect(jsonPath("$.setBy.id").value(coach.getId().toString()))
			.andExpect(jsonPath("$.setBy.firstName").exists())
			.andExpect(jsonPath("$.startValue").value(90.5))
			.andExpect(jsonPath("$.targetValue").value(80))
			.andExpect(jsonPath("$.unit").value("KG"))
			.andExpect(jsonPath("$.status").value("ACTIVE"));
	}

	@Test
	void listOrder() throws Exception {
		AppUser client = client("cl@x.test");
		UUID id = client.getId();
		String first = createId(client, id);
		String second = createId(client, id);
		String third = createId(client, id);
		String fourth = createId(client, id);
		close(client, id, third, "ABANDONED").andExpect(status().isOk());
		testClock.advance(Duration.ofHours(1));
		close(client, id, first, "ACHIEVED").andExpect(status().isOk());
		list(client, id).andExpect(status().isOk())
			.andExpect(jsonPath("$.length()").value(4))
			.andExpect(jsonPath("$[0].id").value(fourth))
			.andExpect(jsonPath("$[1].id").value(second))
			.andExpect(jsonPath("$[2].id").value(first))
			.andExpect(jsonPath("$[3].id").value(third));
	}

	@Test
	void onlyAuthorEdits() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		UUID id = client.getId();
		String goal = JsonPath.read(create(client, id, json(type("WEIGHT_LOSS"), "\"targetDate\":\"2026-12-01\""))
			.andExpect(status().isCreated())
			.andReturn()
			.getResponse()
			.getContentAsString(), "$.id");
		replace(coach, id, goal, simple("MAINTENANCE")).andExpect(status().isForbidden())
			.andExpect(jsonPath("$.code").value("NOT_AUTHOR"));
		replace(client, id, goal, simple("MAINTENANCE")).andExpect(status().isOk())
			.andExpect(jsonPath("$.type").value("MAINTENANCE"))
			.andExpect(jsonPath("$.targetDate").value(nullValue()))
			.andExpect(jsonPath("$.status").value("ACTIVE"));
	}

	@Test
	void eitherSideCloses() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		UUID id = client.getId();
		String first = createId(client, id);
		String second = createId(coach, id);
		close(coach, id, first, "ACHIEVED").andExpect(status().isOk())
			.andExpect(jsonPath("$.status").value("ACHIEVED"))
			.andExpect(jsonPath("$.closedAt").value(TestSupportConfig.START.toString()))
			.andExpect(jsonPath("$.canEdit").value(false))
			.andExpect(jsonPath("$.canChangeStatus").value(false));
		close(client, id, second, "ABANDONED").andExpect(status().isOk())
			.andExpect(jsonPath("$.status").value("ABANDONED"))
			.andExpect(jsonPath("$.closedAt").value(TestSupportConfig.START.toString()));
	}

	@Test
	void closedGoalIsFinal() throws Exception {
		AppUser client = client("cl@x.test");
		UUID id = client.getId();
		String goal = createId(client, id);
		close(client, id, goal, "ACHIEVED").andExpect(status().isOk());
		replace(client, id, goal, simple("MAINTENANCE")).andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("GOAL_CLOSED"));
		close(client, id, goal, "ABANDONED").andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("GOAL_CLOSED"));
	}

	@Test
	void reopenIsRejected() throws Exception {
		AppUser client = client("cl@x.test");
		String goal = createId(client, client.getId());
		expectField(close(client, client.getId(), goal, "ACTIVE"), "status", "INVALID_STATUS_TRANSITION");
		expectField(send(patch("/api/v1/clients/{id}/goals/{g}", client.getId(), goal), client, "{}"), "status",
				"REQUIRED");
	}

	@Test
	void customNeedsDescription() throws Exception {
		AppUser client = client("cl@x.test");
		UUID id = client.getId();
		expectField(create(client, id, simple("CUSTOM")), "description", "DESCRIPTION_REQUIRED");
		expectField(create(client, id, custom("   ")), "description", "DESCRIPTION_REQUIRED");
		create(client, id, custom("Run a 10k")).andExpect(status().isCreated())
			.andExpect(jsonPath("$.description").value("Run a 10k"));
		create(client, id, simple("WEIGHT_LOSS")).andExpect(status().isCreated())
			.andExpect(jsonPath("$.description").value(nullValue()));
		create(client, id, json(type("WEIGHT_LOSS"), "\"description\":\"   \"")).andExpect(status().isCreated())
			.andExpect(jsonPath("$.description").value(nullValue()));
		expectField(create(client, id, json(type("WEIGHT_LOSS"), "\"description\":\"" + "a".repeat(201) + "\"")),
				"description", "TOO_LONG");
	}

	@Test
	void unitAllOrNothing() throws Exception {
		AppUser client = client("cl@x.test");
		UUID id = client.getId();
		expectField(create(client, id, measured("WEIGHT_LOSS", "90", "80", null)), "unit", "UNIT_INCOMPLETE");
		expectField(create(client, id, json(type("WEIGHT_LOSS"), "\"unit\":\"KG\"")), "unit", "UNIT_INCOMPLETE");
		expectField(create(client, id, json(type("WEIGHT_LOSS"), "\"targetValue\":80", "\"unit\":\"KG\"")), "unit",
				"UNIT_INCOMPLETE");
		create(client, id, measured("WEIGHT_LOSS", "90", "80", "KG")).andExpect(status().isCreated());
		create(client, id, simple("WEIGHT_LOSS")).andExpect(status().isCreated());
	}

	@Test
	void valueBounds() throws Exception {
		AppUser client = client("cl@x.test");
		UUID id = client.getId();
		expectField(create(client, id, measured("WEIGHT_LOSS", "0", "80", "KG")), "startValue", "OUT_OF_RANGE");
		expectField(create(client, id, measured("WEIGHT_LOSS", "90", "100000", "KG")), "targetValue",
				"OUT_OF_RANGE");
		create(client, id, measured("WEIGHT_LOSS", "0.01", "99999.99", "KG")).andExpect(status().isCreated());
	}

	@Test
	void valuesAreRoundedBeforeValidationAndStorage() throws Exception {
		AppUser client = client("cl@x.test");
		UUID id = client.getId();
		expectField(create(client, id, measured("WEIGHT_LOSS", "0.004", "80", "KG")), "startValue", "OUT_OF_RANGE");
		expectField(create(client, id, measured("WEIGHT_LOSS", "90", "0.004", "KG")), "targetValue", "OUT_OF_RANGE");
		create(client, id, measured("WEIGHT_LOSS", "90", "80.555", "KG")).andExpect(status().isCreated())
			.andExpect(jsonPath("$.targetValue").value(80.56));
		list(client, id).andExpect(jsonPath("$[0].targetValue").value(80.56));
		String goal = createId(client, id);
		replace(client, id, goal, measured("WEIGHT_LOSS", "80.555", "70", "KG")).andExpect(status().isOk())
			.andExpect(jsonPath("$.startValue").value(80.56));
	}

	@Test
	void targetDateAcceptsDateTimeShape() throws Exception {
		AppUser client = client("cl@x.test");
		create(client, client.getId(), json(type("WEIGHT_LOSS"), "\"targetDate\":\"2026-05-10T00:00:00.000\""))
			.andExpect(status().isCreated())
			.andExpect(jsonPath("$.targetDate").value("2026-05-10"));
	}

	@Test
	void requiredType() throws Exception {
		AppUser client = client("cl@x.test");
		expectField(create(client, client.getId(), "{}"), "type", "REQUIRED");
	}

	@Test
	void flags() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		CoachClient link = fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		UUID id = client.getId();
		String own = createId(client, id);
		String theirs = createId(coach, id);
		String closed = createId(client, id);
		close(client, id, closed, "ACHIEVED").andExpect(status().isOk());
		list(client, id).andExpect(status().isOk())
			.andExpect(jsonPath("$[?(@.id=='" + own + "')].canEdit").value(true))
			.andExpect(jsonPath("$[?(@.id=='" + theirs + "')].canEdit").value(false))
			.andExpect(jsonPath("$[?(@.id=='" + theirs + "')].canChangeStatus").value(true))
			.andExpect(jsonPath("$[?(@.id=='" + closed + "')].canEdit").value(false))
			.andExpect(jsonPath("$[?(@.id=='" + closed + "')].canChangeStatus").value(false));
		list(coach, id).andExpect(status().isOk())
			.andExpect(jsonPath("$[?(@.id=='" + theirs + "')].canEdit").value(true))
			.andExpect(jsonPath("$[?(@.id=='" + own + "')].canEdit").value(false))
			.andExpect(jsonPath("$[?(@.id=='" + closed + "')].canChangeStatus").value(false));
		changeStatus(link, RelationshipStatus.PAUSED);
		list(coach, id).andExpect(status().isOk())
			.andExpect(jsonPath("$[?(@.id=='" + theirs + "')].canEdit").value(false))
			.andExpect(jsonPath("$[?(@.id=='" + theirs + "')].canChangeStatus").value(false))
			.andExpect(jsonPath("$[?(@.id=='" + own + "')].canChangeStatus").value(false));
		create(coach, id, simple("MAINTENANCE")).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("CLIENT_NOT_FOUND"));
		replace(coach, id, theirs, simple("MAINTENANCE")).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("CLIENT_NOT_FOUND"));
		close(coach, id, theirs, "ABANDONED").andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("CLIENT_NOT_FOUND"));
	}

	@Test
	void newCoachSeesPreviousCoachGoals() throws Exception {
		AppUser coachA = coach("a@x.test");
		AppUser coachB = coach("b@x.test");
		AppUser client = client("cl@x.test");
		CoachClient linkA = fixtures.link(coachA, client, RelationshipStatus.ACTIVE);
		String goal = createId(coachA, client.getId());
		changeStatus(linkA, RelationshipStatus.ENDED);
		fixtures.link(coachB, client, RelationshipStatus.ACTIVE);
		list(coachB, client.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$[0].setBy.id").value(coachA.getId().toString()))
			.andExpect(jsonPath("$[0].canEdit").value(false))
			.andExpect(jsonPath("$[0].canChangeStatus").value(true));
		replace(coachB, client.getId(), goal, simple("MAINTENANCE")).andExpect(status().isForbidden())
			.andExpect(jsonPath("$.code").value("NOT_AUTHOR"));
		close(coachB, client.getId(), goal, "ACHIEVED").andExpect(status().isOk());
		list(coachA, client.getId()).andExpect(status().isNotFound());
	}

	@Test
	void deletedAuthorIsNull() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String goal = createId(coach, client.getId());
		fixtures.delete(coach);
		list(client, client.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$[0].setBy").value(nullValue()))
			.andExpect(jsonPath("$[0].canEdit").value(false));
		replace(client, client.getId(), goal, simple("MAINTENANCE")).andExpect(status().isForbidden())
			.andExpect(jsonPath("$.code").value("NOT_AUTHOR"));
	}

	@Test
	void otherClientsGoalIs404() throws Exception {
		AppUser x = client("x@x.test");
		AppUser y = client("y@x.test");
		String goal = createId(x, x.getId());
		replace(y, y.getId(), goal, simple("MAINTENANCE")).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("GOAL_NOT_FOUND"));
		close(y, y.getId(), goal, "ACHIEVED").andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("GOAL_NOT_FOUND"));
		close(y, y.getId(), UUID.randomUUID().toString(), "ACHIEVED").andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("GOAL_NOT_FOUND"));
	}

	@Test
	void checkOrderNotAuthorBeforeCrossFieldValidation() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String goal = createId(client, client.getId());
		replace(coach, client.getId(), goal, measured("WEIGHT_LOSS", "90", "80", null)).andExpect(status().isForbidden())
			.andExpect(jsonPath("$.code").value("NOT_AUTHOR"));
	}

	@Test
	void checkOrderAccessBeforeCrossFieldValidation() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		CoachClient link = fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		changeStatus(link, RelationshipStatus.PAUSED);
		create(coach, client.getId(), measured("WEIGHT_LOSS", "90", "80", null)).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("CLIENT_NOT_FOUND"));
	}

	@Test
	void checkOrderClosedBeforeNotAuthor() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String goal = createId(client, client.getId());
		close(client, client.getId(), goal, "ABANDONED").andExpect(status().isOk());
		replace(coach, client.getId(), goal, measured("WEIGHT_LOSS", "90", "80", null)).andExpect(status().isConflict())
			.andExpect(jsonPath("$.code").value("GOAL_CLOSED"));
	}

	@Test
	void adminGets404() throws Exception {
		AppUser admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "a@x.test");
		AppUser client = client("cl@x.test");
		list(admin, client.getId()).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("CLIENT_NOT_FOUND"));
		create(admin, client.getId(), simple("MAINTENANCE")).andExpect(status().isNotFound());
	}

	@Test
	void goalChangesAreAudited() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String id = JsonPath.read(create(coach, client.getId(), measured("WEIGHT_LOSS", "90", "80", "KG"))
			.andExpect(status().isCreated()).andReturn().getResponse().getContentAsString(), "$.id");
		testClock.advance(Duration.ofSeconds(1));
		replace(coach, client.getId(), id, measured("WEIGHT_LOSS", "90.00", "75", "KG")).andExpect(status().isOk());
		testClock.advance(Duration.ofSeconds(1));
		close(client, client.getId(), id, "ACHIEVED").andExpect(status().isOk());
		List<AuditRow> rows = auditRows.all();
		assertThat(rows).hasSize(3);
		assertThat(rows).allSatisfy(r -> {
			assertThat(r.entityType()).isEqualTo("goal");
			assertThat(r.entityId()).isEqualTo(UUID.fromString(id));
			assertThat(r.subjectUserId()).isEqualTo(client.getId());
		});
		assertThat(rows.get(0).action()).isEqualTo("CREATE");
		assertThat(rows.get(0).actorUserId()).isEqualTo(coach.getId());
		assertThat(rows.get(0).details()).isNull();
		assertThat(rows.get(1).action()).isEqualTo("UPDATE");
		assertThat(rows.get(1).details()).isEqualTo(Map.of("fields", List.of("targetValue")));
		assertThat(rows.get(2).action()).isEqualTo("UPDATE");
		assertThat(rows.get(2).actorUserId()).isEqualTo(client.getId());
		assertThat(rows.get(2).details()).isEqualTo(Map.of("fields", List.of("status")));
	}

}
