package com.anafitlab.backend.profile;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Duration;
import java.time.Instant;
import java.util.List;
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
import com.anafitlab.backend.support.AuditRows;
import com.anafitlab.backend.support.AuditRows.AuditRow;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.MutableClock;
import com.anafitlab.backend.support.TestFixtures;
import com.anafitlab.backend.support.TestSupportConfig;
import com.jayway.jsonpath.JsonPath;

class MeasurementsTest extends IntegrationTestBase {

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

	@Autowired
	JdbcTemplate jdbc;

	@BeforeEach
	void clockToNovember() {
		testClock.set(Instant.parse("2026-11-10T10:00:00Z"));
	}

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

	private static String day(String date, String weight) {
		return "{\"measuredOn\":\"" + date + "\",\"weightKg\":" + weight + "}";
	}

	private ResultActions send(MockHttpServletRequestBuilder request, AppUser actor, String body) throws Exception {
		return mockMvc.perform(request.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor))
			.contentType(MediaType.APPLICATION_JSON)
			.content(body));
	}

	private ResultActions create(AppUser actor, UUID clientId, String body) throws Exception {
		return send(post("/api/v1/clients/{id}/measurements", clientId), actor, body);
	}

	private ResultActions list(AppUser actor, UUID clientId) throws Exception {
		return mockMvc.perform(get("/api/v1/clients/{id}/measurements", clientId)
			.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor)));
	}

	private ResultActions list(AppUser actor, UUID clientId, String from) throws Exception {
		return mockMvc.perform(get("/api/v1/clients/{id}/measurements", clientId).param("from", from)
			.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor)));
	}

	private ResultActions replace(AppUser actor, UUID clientId, String id, String body) throws Exception {
		return send(put("/api/v1/clients/{id}/measurements/{m}", clientId, id), actor, body);
	}

	private ResultActions remove(AppUser actor, UUID clientId, String id) throws Exception {
		return mockMvc.perform(delete("/api/v1/clients/{id}/measurements/{m}", clientId, id)
			.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor)));
	}

	private String createId(AppUser actor, UUID clientId, String body) throws Exception {
		String response = create(actor, clientId, body).andExpect(status().isCreated())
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

	private void expectNotFound(ResultActions result, String code) throws Exception {
		result.andExpect(status().isNotFound()).andExpect(jsonPath("$.code").value(code));
	}

	@Test
	void clientCreatesAndReads() throws Exception {
		AppUser client = client("cl@x.test");
		create(client, client.getId(), day("2026-11-09", "72.4")).andExpect(status().isCreated())
			.andExpect(jsonPath("$.weightKg").value(72.4))
			.andExpect(jsonPath("$.bodyFatPct").value(nullValue()))
			.andExpect(jsonPath("$.recordedBy.id").value(client.getId().toString()))
			.andExpect(jsonPath("$.recordedBy.role").value("CLIENT"))
			.andExpect(jsonPath("$.canEdit").value(true));
		list(client, client.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$.items", hasSize(1)))
			.andExpect(jsonPath("$.items[0].measuredOn").value("2026-11-09"));
	}

	@Test
	void coachCreates() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		create(coach, client.getId(), "{\"measuredOn\":\"2026-11-09\",\"waistCm\":80.5,\"notes\":\" gym \"}")
			.andExpect(status().isCreated())
			.andExpect(jsonPath("$.recordedBy.id").value(coach.getId().toString()))
			.andExpect(jsonPath("$.recordedBy.role").value("COACH"))
			.andExpect(jsonPath("$.notes").value("gym"))
			.andExpect(jsonPath("$.canEdit").value(true));
	}

	@Test
	void listOrderAndFrom() throws Exception {
		AppUser client = client("cl@x.test");
		create(client, client.getId(), day("2026-11-01", "70"));
		create(client, client.getId(), day("2026-11-03", "71"));
		testClock.advance(Duration.ofMinutes(5));
		create(client, client.getId(), day("2026-11-03", "72"));
		list(client, client.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$.items", hasSize(3)))
			.andExpect(jsonPath("$.items[0].weightKg").value(72))
			.andExpect(jsonPath("$.items[1].weightKg").value(71))
			.andExpect(jsonPath("$.items[2].weightKg").value(70));
		list(client, client.getId(), "2026-11-02").andExpect(status().isOk())
			.andExpect(jsonPath("$.items", hasSize(2)));
	}

	@Test
	void rounding() throws Exception {
		AppUser client = client("cl@x.test");
		create(client, client.getId(), "{\"measuredOn\":\"2026-11-09\",\"weightKg\":72.456,\"waistCm\":80.25}")
			.andExpect(status().isCreated())
			.andExpect(jsonPath("$.weightKg").value(72.46))
			.andExpect(jsonPath("$.waistCm").value(80.3));
	}

	@Test
	void strangersGet404() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		AppUser other = client("o@x.test");
		AppUser stranger = coach("s@x.test");
		AppUser former = coach("f@x.test");
		CoachClient link = fixtures.link(former, client, RelationshipStatus.ACTIVE);
		changeStatus(link, RelationshipStatus.ENDED);
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		for (AppUser actor : new AppUser[] { other, stranger, former }) {
			expectNotFound(list(actor, client.getId()), "CLIENT_NOT_FOUND");
			expectNotFound(create(actor, client.getId(), day("2026-11-09", "70")), "CLIENT_NOT_FOUND");
		}
	}

	@Test
	void pausedCoachReadsOnly() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		CoachClient link = fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String id = createId(coach, client.getId(), day("2026-11-09", "70"));
		changeStatus(link, RelationshipStatus.PAUSED);
		list(coach, client.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$.items", hasSize(1)))
			.andExpect(jsonPath("$.items[0].canEdit").value(false));
		expectNotFound(create(coach, client.getId(), day("2026-11-09", "71")), "CLIENT_NOT_FOUND");
		expectNotFound(replace(coach, client.getId(), id, day("2026-11-09", "71")), "CLIENT_NOT_FOUND");
		expectNotFound(remove(coach, client.getId(), id), "CLIENT_NOT_FOUND");
		list(client, client.getId()).andExpect(jsonPath("$.items", hasSize(1)))
			.andExpect(jsonPath("$.items[0].weightKg").value(70));
	}

	@Test
	void clientWithoutCoachCanAdd() throws Exception {
		AppUser client = client("cl@x.test");
		create(client, client.getId(), day("2026-11-09", "70")).andExpect(status().isCreated());
	}

	@Test
	void onlyAuthorChanges() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String byClient = createId(client, client.getId(), day("2026-11-08", "70"));
		String byCoach = createId(coach, client.getId(), day("2026-11-09", "71"));
		replace(coach, client.getId(), byClient, day("2026-11-08", "75")).andExpect(status().isForbidden())
			.andExpect(jsonPath("$.code").value("NOT_AUTHOR"));
		remove(coach, client.getId(), byClient).andExpect(status().isForbidden())
			.andExpect(jsonPath("$.code").value("NOT_AUTHOR"));
		replace(client, client.getId(), byCoach, day("2026-11-09", "75")).andExpect(status().isForbidden())
			.andExpect(jsonPath("$.code").value("NOT_AUTHOR"));
		remove(client, client.getId(), byCoach).andExpect(status().isForbidden())
			.andExpect(jsonPath("$.code").value("NOT_AUTHOR"));
		replace(client, client.getId(), byClient, day("2026-11-08", "69.5")).andExpect(status().isOk())
			.andExpect(jsonPath("$.weightKg").value(69.5));
	}

	@Test
	void formerCoachEntriesAreReadOnly() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		CoachClient link = fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String id = createId(coach, client.getId(), day("2026-11-09", "70"));
		changeStatus(link, RelationshipStatus.ENDED);
		list(client, client.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$.items", hasSize(1)))
			.andExpect(jsonPath("$.items[0].canEdit").value(false));
		replace(client, client.getId(), id, day("2026-11-09", "71")).andExpect(status().isForbidden())
			.andExpect(jsonPath("$.code").value("NOT_AUTHOR"));
	}

	@Test
	void newCoachSeesHistory() throws Exception {
		AppUser first = coach("c1@x.test");
		AppUser second = coach("c2@x.test");
		AppUser client = client("cl@x.test");
		CoachClient link = fixtures.link(first, client, RelationshipStatus.ACTIVE);
		create(first, client.getId(), day("2026-11-08", "70")).andExpect(status().isCreated());
		create(client, client.getId(), day("2026-11-09", "71")).andExpect(status().isCreated());
		changeStatus(link, RelationshipStatus.ENDED);
		fixtures.link(second, client, RelationshipStatus.ACTIVE);
		list(second, client.getId()).andExpect(status().isOk()).andExpect(jsonPath("$.items", hasSize(2)));
	}

	@Test
	void bodyCompositionIsStoredAndReturned() throws Exception {
		AppUser client = client("cl@x.test");
		String id = createId(client, client.getId(),
				"{\"measuredOn\":\"2026-11-09\",\"fatMassKg\":14.26,\"musclePct\":41.2,\"muscleMassKg\":30.5}");
		list(client, client.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$.items[0].id").value(id))
			.andExpect(jsonPath("$.items[0].fatMassKg").value(14.3))
			.andExpect(jsonPath("$.items[0].musclePct").value(41.2))
			.andExpect(jsonPath("$.items[0].muscleMassKg").value(30.5))
			.andExpect(jsonPath("$.items[0].weightKg").value(nullValue()));
		testClock.advance(Duration.ofSeconds(1));
		replace(client, client.getId(), id,
				"{\"measuredOn\":\"2026-11-09\",\"fatMassKg\":14.3,\"musclePct\":41.2,\"muscleMassKg\":31}")
			.andExpect(status().isOk())
			.andExpect(jsonPath("$.muscleMassKg").value(31.0));
		AuditRow update = auditRows.all().stream().filter(r -> r.action().equals("UPDATE")).findFirst().orElseThrow();
		assertThat(update.details()).isEqualTo(Map.of("fields", List.of("muscleMassKg")));
	}

	@Test
	void validation() throws Exception {
		AppUser client = client("cl@x.test");
		UUID id = client.getId();
		expectField(create(client, id, "{\"measuredOn\":\"2026-11-09\"}"), "values", "REQUIRED");
		expectField(create(client, id, "{\"measuredOn\":\"2026-11-09\",\"notes\":\"only\"}"), "values", "REQUIRED");
		expectField(create(client, id, "{\"weightKg\":70}"), "measuredOn", "REQUIRED");
		String[][] bounds = { { "weightKg", "19.9" }, { "weightKg", "400.1" }, { "bodyFatPct", "1.9" },
				{ "bodyFatPct", "70.1" }, { "waistCm", "9.9" }, { "waistCm", "300.1" }, { "hipsCm", "9.9" },
				{ "chestCm", "300.1" }, { "armCm", "9.9" }, { "thighCm", "300.1" }, { "fatMassKg", "0.9" },
				{ "fatMassKg", "300.1" }, { "musclePct", "9.9" }, { "musclePct", "90.1" }, { "muscleMassKg", "4.9" },
				{ "muscleMassKg", "250.1" } };
		for (String[] bound : bounds) {
			expectField(create(client, id, "{\"measuredOn\":\"2026-11-09\",\"" + bound[0] + "\":" + bound[1] + "}"),
					bound[0], "OUT_OF_RANGE");
		}
		create(client, id, "{\"measuredOn\":\"2026-11-09\",\"weightKg\":20,\"bodyFatPct\":70,\"waistCm\":10,\"hipsCm\":300}")
			.andExpect(status().isCreated());
		expectField(create(client, id,
				"{\"measuredOn\":\"2026-11-09\",\"weightKg\":70,\"notes\":\"" + "a".repeat(1001) + "\"}"),
				"notes", "TOO_LONG");
	}

	@Test
	void futureDateUsesClientTimezone() throws Exception {
		testClock.set(Instant.parse("2026-11-16T22:30:00Z"));
		AppUser client = client("cl@x.test");
		jdbc.update("UPDATE app_user SET timezone = 'Europe/Bucharest' WHERE id = ?", client.getId());
		create(client, client.getId(), day("2026-11-17", "70")).andExpect(status().isCreated());
		expectField(create(client, client.getId(), day("2026-11-18", "70")), "measuredOn", "IN_FUTURE");
		jdbc.update("UPDATE app_user SET timezone = 'UTC' WHERE id = ?", client.getId());
		expectField(create(client, client.getId(), day("2026-11-17", "70")), "measuredOn", "IN_FUTURE");
	}

	@Test
	void unknownIdIs404() throws Exception {
		AppUser client = client("cl@x.test");
		AppUser other = client("o@x.test");
		String othersId = createId(other, other.getId(), day("2026-11-09", "70"));
		for (String id : new String[] { UUID.randomUUID().toString(), othersId }) {
			expectNotFound(replace(client, client.getId(), id, day("2026-11-09", "70")), "MEASUREMENT_NOT_FOUND");
			expectNotFound(remove(client, client.getId(), id), "MEASUREMENT_NOT_FOUND");
		}
	}

	@Test
	void deleteRemoves() throws Exception {
		AppUser client = client("cl@x.test");
		String id = createId(client, client.getId(), day("2026-11-09", "70"));
		remove(client, client.getId(), id).andExpect(status().isNoContent());
		list(client, client.getId()).andExpect(jsonPath("$.items", hasSize(0)));
	}

	@Test
	void measurementChangesAreAudited() throws Exception {
		AppUser client = client("cl@x.test");
		String id = createId(client, client.getId(), day("2026-11-09", "72.4"));
		testClock.advance(Duration.ofSeconds(1));
		replace(client, client.getId(), id,
				"{\"measuredOn\":\"2026-11-09\",\"weightKg\":73,\"notes\":\"after lunch\"}")
			.andExpect(status().isOk());
		testClock.advance(Duration.ofSeconds(1));
		remove(client, client.getId(), id).andExpect(status().isNoContent());
		List<AuditRow> rows = auditRows.all();
		assertThat(rows).hasSize(3);
		assertThat(rows).allSatisfy(r -> {
			assertThat(r.entityType()).isEqualTo("progress_measurement");
			assertThat(r.entityId()).isEqualTo(UUID.fromString(id));
			assertThat(r.actorUserId()).isEqualTo(client.getId());
			assertThat(r.subjectUserId()).isEqualTo(client.getId());
		});
		assertThat(rows.get(0).action()).isEqualTo("CREATE");
		assertThat(rows.get(0).details()).isNull();
		assertThat(rows.get(1).action()).isEqualTo("UPDATE");
		assertThat(rows.get(1).details()).isEqualTo(Map.of("fields", List.of("weightKg", "notes")));
		assertThat(rows.get(2).action()).isEqualTo("DELETE");
		assertThat(rows.get(2).details()).isNull();
	}

	@Test
	void unchangedUpdateLogsEmptyFields() throws Exception {
		AppUser client = client("cl@x.test");
		String id = createId(client, client.getId(), day("2026-11-09", "72.4"));
		testClock.advance(Duration.ofSeconds(1));
		replace(client, client.getId(), id, day("2026-11-09", "72.40")).andExpect(status().isOk());
		List<AuditRow> rows = auditRows.all();
		assertThat(rows).hasSize(2);
		assertThat(rows.get(1).action()).isEqualTo("UPDATE");
		assertThat(rows.get(1).details()).isEqualTo(Map.of("fields", List.of()));
	}

	@Test
	void rejectedWritesAreNotAudited() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client("cl@x.test");
		CoachClient link = fixtures.link(coach, client, RelationshipStatus.ACTIVE);
		String id = createId(client, client.getId(), day("2026-11-09", "70"));
		int before = auditRows.all().size();
		create(client, client.getId(), day("2026-11-09", "400.5")).andExpect(status().isBadRequest());
		replace(coach, client.getId(), id, day("2026-11-09", "75")).andExpect(status().isForbidden());
		changeStatus(link, RelationshipStatus.PAUSED);
		create(coach, client.getId(), day("2026-11-09", "71")).andExpect(status().isNotFound());
		assertThat(auditRows.all()).hasSize(before);
	}

}
