package com.anafitlab.backend.profile;

import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.patch;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneOffset;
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

class HealthNotesTest extends IntegrationTestBase {

	private static final LocalDate TODAY = TestSupportConfig.START.atZone(ZoneOffset.UTC).toLocalDate();

	@Autowired
	MockMvc mockMvc;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	CoachClientRepository links;

	@Autowired
	AuditRows auditRows;

	@Autowired
	MutableClock clock;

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

	private static String json(String type, String description, String sinceDate) {
		return "{" + (type == null ? "" : "\"type\":\"" + type + "\",") + "\"description\":\"" + description + "\""
				+ (sinceDate == null ? "" : ",\"sinceDate\":\"" + sinceDate + "\"") + "}";
	}

	private ResultActions send(MockHttpServletRequestBuilder request, AppUser actor, String body) throws Exception {
		return mockMvc.perform(request.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor))
			.contentType(MediaType.APPLICATION_JSON)
			.content(body));
	}

	private ResultActions create(AppUser actor, UUID clientId, String body) throws Exception {
		return send(post("/api/v1/clients/{id}/health-notes", clientId), actor, body);
	}

	private ResultActions list(AppUser actor, UUID clientId) throws Exception {
		return mockMvc.perform(get("/api/v1/clients/{id}/health-notes", clientId).header(HttpHeaders.AUTHORIZATION,
				fixtures.bearer(actor)));
	}

	private ResultActions replace(AppUser actor, UUID clientId, String noteId, String body) throws Exception {
		return send(put("/api/v1/clients/{id}/health-notes/{n}", clientId, noteId), actor, body);
	}

	private ResultActions setActive(AppUser actor, UUID clientId, String noteId, boolean active) throws Exception {
		return send(patch("/api/v1/clients/{id}/health-notes/{n}", clientId, noteId), actor,
				"{\"active\":" + active + "}");
	}

	private String createId(AppUser actor, UUID clientId, String description) throws Exception {
		String response = create(actor, clientId, json("INJURY", description, "2025-06-01")).andExpect(status().isCreated())
			.andReturn()
			.getResponse()
			.getContentAsString();
		return JsonPath.read(response, "$.id");
	}

	@Test
	void clientAndActiveCoachCreate() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		create(client, client.getId(), json("INJURY", "  Knee  ", "2025-06-01")).andExpect(status().isCreated())
			.andExpect(jsonPath("$.createdBy.id").value(client.getId().toString()))
			.andExpect(jsonPath("$.createdBy.role").value("CLIENT"))
			.andExpect(jsonPath("$.description").value("Knee"))
			.andExpect(jsonPath("$.sinceDate").value("2025-06-01"))
			.andExpect(jsonPath("$.active").value(true));
		create(coach, client.getId(), json("LIMITATION", "No jumping", null)).andExpect(status().isCreated())
			.andExpect(jsonPath("$.createdBy.id").value(coach.getId().toString()))
			.andExpect(jsonPath("$.createdBy.firstName").exists())
			.andExpect(jsonPath("$.sinceDate").value(nullValue()))
			.andExpect(jsonPath("$.active").value(true));
	}

	@Test
	void listOrdersActiveFirstThenNewest() throws Exception {
		AppUser client = client("cl@x.test");
		String first = createId(client, client.getId(), "first");
		String second = createId(client, client.getId(), "second");
		String third = createId(client, client.getId(), "third");
		setActive(client, client.getId(), second, false).andExpect(status().isOk());
		list(client, client.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$.length()").value(3))
			.andExpect(jsonPath("$[0].id").value(third))
			.andExpect(jsonPath("$[1].id").value(first))
			.andExpect(jsonPath("$[2].id").value(second))
			.andExpect(jsonPath("$[2].active").value(false));
	}

	@Test
	void onlyAuthorEdits() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String id = createId(client, client.getId(), "Knee");
		replace(coach, client.getId(), id, json("INJURY", "Changed", null)).andExpect(status().isForbidden())
			.andExpect(jsonPath("$.code").value("NOT_AUTHOR"));
		replace(client, client.getId(), id, json("OTHER", "Changed", null)).andExpect(status().isOk())
			.andExpect(jsonPath("$.type").value("OTHER"))
			.andExpect(jsonPath("$.description").value("Changed"))
			.andExpect(jsonPath("$.sinceDate").value(nullValue()))
			.andExpect(jsonPath("$.active").value(true));
	}

	@Test
	void eitherSideTogglesActive() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String id = createId(client, client.getId(), "Knee");
		setActive(coach, client.getId(), id, false).andExpect(status().isOk()).andExpect(jsonPath("$.active").value(false));
		setActive(client, client.getId(), id, true).andExpect(status().isOk()).andExpect(jsonPath("$.active").value(true));
	}

	@Test
	void flagsPerCaller() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String own = createId(client, client.getId(), "mine");
		String theirs = createId(coach, client.getId(), "coach note");
		list(client, client.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$[?(@.id=='" + own + "')].canEdit").value(true))
			.andExpect(jsonPath("$[?(@.id=='" + theirs + "')].canEdit").value(false))
			.andExpect(jsonPath("$[?(@.id=='" + own + "')].canChangeStatus").value(true))
			.andExpect(jsonPath("$[?(@.id=='" + theirs + "')].canChangeStatus").value(true));
		list(coach, client.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$[?(@.id=='" + own + "')].canEdit").value(false))
			.andExpect(jsonPath("$[?(@.id=='" + theirs + "')].canEdit").value(true));
	}

	@Test
	void pausedCoachGetsNoEditFlags() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		CoachClient link = fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String id = createId(coach, client.getId(), "coach note");
		changeStatus(link, RelationshipStatus.PAUSED);
		list(coach, client.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$[0].canEdit").value(false))
			.andExpect(jsonPath("$[0].canChangeStatus").value(false));
		create(coach, client.getId(), json("INJURY", "x", null)).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("CLIENT_NOT_FOUND"));
		replace(coach, client.getId(), id, json("INJURY", "x", null)).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("CLIENT_NOT_FOUND"));
		setActive(coach, client.getId(), id, false).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("CLIENT_NOT_FOUND"));
	}

	@Test
	void newCoachSeesPreviousCoachNotes() throws Exception {
		AppUser coachA = coach("a@x.test");
		AppUser coachB = coach("b@x.test");
		AppUser client = client("cl@x.test");
		CoachClient linkA = fixtures.link(coachA, client, RelationshipStatus.ACTIVE);
		String id = createId(coachA, client.getId(), "from A");
		changeStatus(linkA, RelationshipStatus.ENDED);
		fixtures.link(coachB, client, RelationshipStatus.ACTIVE);
		list(coachB, client.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$[0].createdBy.id").value(coachA.getId().toString()))
			.andExpect(jsonPath("$[0].canEdit").value(false));
		setActive(coachB, client.getId(), id, false).andExpect(status().isOk());
		replace(coachB, client.getId(), id, json("INJURY", "x", null)).andExpect(status().isForbidden())
			.andExpect(jsonPath("$.code").value("NOT_AUTHOR"));
		list(coachA, client.getId()).andExpect(status().isNotFound());
	}

	@Test
	void deletedAuthorIsNull() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String id = createId(coach, client.getId(), "coach note");
		fixtures.delete(coach);
		list(client, client.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$[0].createdBy").value(nullValue()))
			.andExpect(jsonPath("$[0].canEdit").value(false));
		replace(client, client.getId(), id, json("INJURY", "x", null)).andExpect(status().isForbidden())
			.andExpect(jsonPath("$.code").value("NOT_AUTHOR"));
	}

	@Test
	void otherClientsNoteIs404() throws Exception {
		AppUser x = client("x@x.test");
		AppUser y = client("y@x.test");
		String id = createId(x, x.getId(), "x note");
		replace(y, y.getId(), id, json("INJURY", "x", null)).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("HEALTH_NOTE_NOT_FOUND"));
		setActive(y, y.getId(), id, false).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("HEALTH_NOTE_NOT_FOUND"));
		replace(y, y.getId(), UUID.randomUUID().toString(), json("INJURY", "x", null)).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("HEALTH_NOTE_NOT_FOUND"));
	}

	@Test
	void validation() throws Exception {
		AppUser client = client("cl@x.test");
		UUID id = client.getId();
		create(client, id, json("INJURY", "   ", null)).andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[0].field").value("description"))
			.andExpect(jsonPath("$.errors[0].code").value("REQUIRED"));
		create(client, id, json("INJURY", "a".repeat(501), null)).andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[0].field").value("description"))
			.andExpect(jsonPath("$.errors[0].code").value("TOO_LONG"));
		create(client, id, json("INJURY", "ok", TODAY.plusDays(1).toString())).andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[0].field").value("sinceDate"))
			.andExpect(jsonPath("$.errors[0].code").value("IN_FUTURE"));
		create(client, id, json(null, "ok", null)).andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[0].field").value("type"))
			.andExpect(jsonPath("$.errors[0].code").value("REQUIRED"));
		create(client, id, json("INJURY", "ok", TODAY.toString())).andExpect(status().isCreated());
		String note = createId(client, id, "n");
		send(patch("/api/v1/clients/{id}/health-notes/{n}", id, note), client, "{}").andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[0].field").value("active"))
			.andExpect(jsonPath("$.errors[0].code").value("REQUIRED"));
	}

	@Test
	void sinceDateAcceptsDateTimeShape() throws Exception {
		AppUser client = client("cl@x.test");
		create(client, client.getId(), json("INJURY", "ok", "2025-05-10T00:00:00.000")).andExpect(status().isCreated())
			.andExpect(jsonPath("$.sinceDate").value("2025-05-10"));
	}

	@Test
	void todayIsTheClientsOwnDate() throws Exception {
		AppUser client = client("cl@x.test");
		clock.set(Instant.parse("2026-01-15T23:30:00Z"));
		create(client, client.getId(), json("INJURY", "ok", "2026-01-16")).andExpect(status().isCreated());
		create(client, client.getId(), json("INJURY", "ok", "2026-01-17")).andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[0].code").value("IN_FUTURE"));
	}

	@Test
	void trimmedDescriptionLengthIsMeasured() throws Exception {
		AppUser client = client("cl@x.test");
		create(client, client.getId(), json("INJURY", "  " + "a".repeat(500) + "  ", null))
			.andExpect(status().isCreated());
	}

	@Test
	void checkOrderAuthorBeforeCrossFieldValidation() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String id = createId(client, client.getId(), "Knee");
		replace(coach, client.getId(), id, json("INJURY", "valid", null)).andExpect(status().isForbidden())
			.andExpect(jsonPath("$.code").value("NOT_AUTHOR"));
		replace(coach, client.getId(), id, json("INJURY", "valid", TODAY.plusDays(1).toString()))
			.andExpect(status().isForbidden())
			.andExpect(jsonPath("$.code").value("NOT_AUTHOR"));
	}

	@Test
	void checkOrderAccessBeforeCrossFieldValidation() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		CoachClient link = fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		changeStatus(link, RelationshipStatus.PAUSED);
		create(coach, client.getId(), json("INJURY", "valid", TODAY.plusDays(1).toString()))
			.andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("CLIENT_NOT_FOUND"));
	}

	@Test
	void adminGets404() throws Exception {
		AppUser admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "a@x.test");
		AppUser client = client("cl@x.test");
		list(admin, client.getId()).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("CLIENT_NOT_FOUND"));
		create(admin, client.getId(), json("INJURY", "x", null)).andExpect(status().isNotFound());
	}

	@Test
	void coachListIsAudited() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		CoachClient link = fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		createId(client, client.getId(), "one");
		createId(client, client.getId(), "two");
		int before = auditRows.all().size();
		list(coach, client.getId()).andExpect(status().isOk());
		List<AuditRow> rows = auditRows.all();
		org.assertj.core.api.Assertions.assertThat(rows).hasSize(before + 1);
		AuditRow row = rows.stream().filter(r -> r.action().equals("ACCESS_MEDICAL_INFO")).findFirst().orElseThrow();
		org.assertj.core.api.Assertions.assertThat(row.action()).isEqualTo("ACCESS_MEDICAL_INFO");
		org.assertj.core.api.Assertions.assertThat(row.entityType()).isEqualTo("medical_info");
		org.assertj.core.api.Assertions.assertThat(row.entityId()).isNull();
		org.assertj.core.api.Assertions.assertThat(row.actorUserId()).isEqualTo(coach.getId());
		org.assertj.core.api.Assertions.assertThat(row.subjectUserId()).isEqualTo(client.getId());
		org.assertj.core.api.Assertions.assertThat(row.details()).isEqualTo(Map.of("count", 2));
		org.assertj.core.api.Assertions.assertThat(row.ip()).isEqualTo("127.0.0.1");
		changeStatus(link, RelationshipStatus.PAUSED);
		list(coach, client.getId()).andExpect(status().isOk());
		org.assertj.core.api.Assertions.assertThat(auditRows.all()).hasSize(before + 2);
	}

	@Test
	void clientOwnListIsNotAudited() throws Exception {
		AppUser client = client("cl@x.test");
		createId(client, client.getId(), "one");
		list(client, client.getId()).andExpect(status().isOk());
		org.assertj.core.api.Assertions.assertThat(auditRows.all())
			.noneMatch(r -> r.action().equals("ACCESS_MEDICAL_INFO"));
	}

	@Test
	void endedCoachListIsNotAudited() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		CoachClient link = fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		changeStatus(link, RelationshipStatus.ENDED);
		list(coach, client.getId()).andExpect(status().isNotFound());
		org.assertj.core.api.Assertions.assertThat(auditRows.all()).isEmpty();
	}

	@Test
	void noteWritesAreAudited() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String id = createId(coach, client.getId(), "Knee");
		clock.advance(java.time.Duration.ofSeconds(1));
		replace(coach, client.getId(), id, json("INJURY", "Changed", "2025-06-01")).andExpect(status().isOk());
		clock.advance(java.time.Duration.ofSeconds(1));
		setActive(client, client.getId(), id, false).andExpect(status().isOk());
		clock.advance(java.time.Duration.ofSeconds(1));
		setActive(client, client.getId(), id, false).andExpect(status().isOk());
		List<AuditRow> rows = auditRows.all();
		org.assertj.core.api.Assertions.assertThat(rows).hasSize(4);
		org.assertj.core.api.Assertions.assertThat(rows).allSatisfy(r -> {
			org.assertj.core.api.Assertions.assertThat(r.entityType()).isEqualTo("medical_info");
			org.assertj.core.api.Assertions.assertThat(r.entityId()).isEqualTo(UUID.fromString(id));
			org.assertj.core.api.Assertions.assertThat(r.subjectUserId()).isEqualTo(client.getId());
		});
		org.assertj.core.api.Assertions.assertThat(rows.get(0).action()).isEqualTo("CREATE");
		org.assertj.core.api.Assertions.assertThat(rows.get(0).details()).isNull();
		org.assertj.core.api.Assertions.assertThat(rows.get(0).actorUserId()).isEqualTo(coach.getId());
		org.assertj.core.api.Assertions.assertThat(rows.get(1).action()).isEqualTo("UPDATE");
		org.assertj.core.api.Assertions.assertThat(rows.get(1).details()).isEqualTo(Map.of("fields", List.of("description")));
		org.assertj.core.api.Assertions.assertThat(rows.get(1).actorUserId()).isEqualTo(coach.getId());
		org.assertj.core.api.Assertions.assertThat(rows.get(2).action()).isEqualTo("UPDATE");
		org.assertj.core.api.Assertions.assertThat(rows.get(2).details()).isEqualTo(Map.of("fields", List.of("active")));
		org.assertj.core.api.Assertions.assertThat(rows.get(2).actorUserId()).isEqualTo(client.getId());
		org.assertj.core.api.Assertions.assertThat(rows.get(3).details()).isEqualTo(Map.of("fields", List.of()));
		org.assertj.core.api.Assertions.assertThat(rows.get(3).actorUserId()).isEqualTo(client.getId());
	}

	@Test
	void notAuthorIsNotAudited() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String id = createId(client, client.getId(), "Knee");
		int before = auditRows.all().size();
		replace(coach, client.getId(), id, json("INJURY", "Changed", null)).andExpect(status().isForbidden());
		org.assertj.core.api.Assertions.assertThat(auditRows.all()).hasSize(before);
	}

}
