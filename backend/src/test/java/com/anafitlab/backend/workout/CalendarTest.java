package com.anafitlab.backend.workout;

import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.util.UUID;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.TestFixtures;

class CalendarTest extends IntegrationTestBase {

	private static final String URL = "/api/v1/coach/calendar";

	@Autowired
	MockMvc mockMvc;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	JdbcTemplate jdbc;

	private AppUser coach(String email) {
		return fixtures.user(Role.COACH, UserStatus.ACTIVE, email);
	}

	private AppUser client(AppUser coach, String email, String first, String last, RelationshipStatus status) {
		AppUser client = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, email, first, last);
		fixtures.link(coach, client, status);
		return client;
	}

	private void book(AppUser coach, AppUser client, String date, String name) {
		jdbc.update("INSERT INTO workout (coach_id, client_id, scheduled_date, name) VALUES (?, ?, ?::date, ?)",
				coach.getId(), client == null ? null : client.getId(), date, name);
	}

	private ResultActions get(AppUser actor, String query) throws Exception {
		return mockMvc.perform(MockMvcRequestBuilders.get(URL + query).header(HttpHeaders.AUTHORIZATION,
				fixtures.bearer(actor)));
	}

	@Test
	void listsBookingsInRangeInclusive() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client(coach, "k@x.test", "Ana", "Pop", RelationshipStatus.ACTIVE);
		book(coach, client, "2026-11-03", "A");
		book(coach, client, "2026-11-04", "B");
		book(coach, client, "2026-11-09", "C");
		book(coach, client, "2026-11-10", "D");
		get(coach, "?from=2026-11-03&to=2026-11-09").andExpect(status().isOk())
			.andExpect(jsonPath("$", hasSize(3)))
			.andExpect(jsonPath("$[0].date").value("2026-11-03"))
			.andExpect(jsonPath("$[0].workoutName").value("A"))
			.andExpect(jsonPath("$[0].id").isString())
			.andExpect(jsonPath("$[0].clientId").value(client.getId().toString()))
			.andExpect(jsonPath("$[0].clientFirstName").value("Ana"))
			.andExpect(jsonPath("$[0].clientLastName").value("Pop"))
			.andExpect(jsonPath("$[0].status").value("PLANNED"))
			.andExpect(jsonPath("$[0].relationshipStatus").value("ACTIVE"))
			.andExpect(jsonPath("$[1].date").value("2026-11-04"))
			.andExpect(jsonPath("$[2].date").value("2026-11-09"));
	}

	@Test
	void sortsWithinADay() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser zed = client(coach, "z@x.test", "Zed", "Adams", RelationshipStatus.ACTIVE);
		AppUser bob = client(coach, "b@x.test", "Bob", "Young", RelationshipStatus.ACTIVE);
		AppUser abe = client(coach, "a@x.test", "Abe", "Young", RelationshipStatus.ACTIVE);
		book(coach, bob, "2026-11-03", "Z workout");
		book(coach, abe, "2026-11-03", "Pull");
		book(coach, abe, "2026-11-03", "legs");
		book(coach, zed, "2026-11-03", "Push");
		get(coach, "?from=2026-11-03&to=2026-11-03").andExpect(status().isOk())
			.andExpect(jsonPath("$", hasSize(4)))
			.andExpect(jsonPath("$[0].clientLastName").value("Adams"))
			.andExpect(jsonPath("$[1].clientFirstName").value("Abe"))
			.andExpect(jsonPath("$[1].workoutName").value("legs"))
			.andExpect(jsonPath("$[2].workoutName").value("Pull"))
			.andExpect(jsonPath("$[3].clientFirstName").value("Bob"));
	}

	@Test
	void timesAndOrder() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser zed = client(coach, "z@x.test", "Zed", "Adams", RelationshipStatus.ACTIVE);
		AppUser bob = client(coach, "b@x.test", "Bob", "Young", RelationshipStatus.ACTIVE);
		AppUser abe = client(coach, "a@x.test", "Abe", "Zorn", RelationshipStatus.ACTIVE);
		book(coach, zed, "2026-11-03", "Nine");
		book(coach, bob, "2026-11-03", "Half seven");
		book(coach, abe, "2026-11-03", "Untimed");
		jdbc.update("UPDATE workout SET start_time = '09:00', duration_minutes = 60 WHERE name = 'Nine'");
		jdbc.update("UPDATE workout SET start_time = '07:30', duration_minutes = 45 WHERE name = 'Half seven'");
		get(coach, "?from=2026-11-03&to=2026-11-03").andExpect(status().isOk())
			.andExpect(jsonPath("$", hasSize(3)))
			.andExpect(jsonPath("$[0].workoutName").value("Untimed"))
			.andExpect(jsonPath("$[0].startTime").doesNotExist())
			.andExpect(jsonPath("$[0].durationMinutes").doesNotExist())
			.andExpect(jsonPath("$[1].workoutName").value("Half seven"))
			.andExpect(jsonPath("$[1].startTime").value("07:30"))
			.andExpect(jsonPath("$[1].durationMinutes").value(45))
			.andExpect(jsonPath("$[2].workoutName").value("Nine"))
			.andExpect(jsonPath("$[2].startTime").value("09:00"))
			.andExpect(jsonPath("$[2].durationMinutes").value(60));
	}

	@Test
	void clientFilter() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser other = coach("o@x.test");
		AppUser one = client(coach, "1@x.test", "Ana", "Pop", RelationshipStatus.ACTIVE);
		AppUser two = client(coach, "2@x.test", "Ion", "Rus", RelationshipStatus.ACTIVE);
		AppUser foreign = client(other, "3@x.test", "Eva", "Lup", RelationshipStatus.ACTIVE);
		book(coach, one, "2026-11-03", "A");
		book(coach, two, "2026-11-03", "B");
		book(other, foreign, "2026-11-03", "C");
		get(coach, "?from=2026-11-01&to=2026-11-30&clientId=" + one.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$", hasSize(1)))
			.andExpect(jsonPath("$[0].workoutName").value("A"));
		get(coach, "?from=2026-11-01&to=2026-11-30&clientId=" + UUID.randomUUID()).andExpect(status().isOk())
			.andExpect(jsonPath("$", hasSize(0)));
		get(coach, "?from=2026-11-01&to=2026-11-30&clientId=" + foreign.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$", hasSize(0)));
	}

	@Test
	void rangeRules() throws Exception {
		AppUser coach = coach("c@x.test");
		get(coach, "?from=2026-11-01&to=2026-12-12").andExpect(status().isOk());
		get(coach, "?from=2026-11-01&to=2026-12-13").andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("VALIDATION_FAILED"))
			.andExpect(jsonPath("$.errors[0].field").value("to"))
			.andExpect(jsonPath("$.errors[0].code").value("OUT_OF_RANGE"));
		get(coach, "?from=2026-11-05&to=2026-11-04").andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("VALIDATION_FAILED"))
			.andExpect(jsonPath("$.errors[0].field").value("to"))
			.andExpect(jsonPath("$.errors[0].code").value("OUT_OF_RANGE"));
		get(coach, "?from=2026-11-05").andExpect(status().isBadRequest());
	}

	@Test
	void calendarRejectsMalformedDate() throws Exception {
		AppUser coach = coach("c@x.test");
		get(coach, "?from=2026-13-01&to=2026-12-01").andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("MALFORMED_REQUEST"));
	}

	@Test
	void pausedShownEndedHidden() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser paused = client(coach, "p@x.test", "Pia", "Pop", RelationshipStatus.PAUSED);
		AppUser ended = client(coach, "e@x.test", "Eli", "End", RelationshipStatus.ENDED);
		book(coach, paused, "2026-11-03", "A");
		book(coach, ended, "2026-11-03", "B");
		get(coach, "?from=2026-11-01&to=2026-11-30").andExpect(status().isOk())
			.andExpect(jsonPath("$", hasSize(1)))
			.andExpect(jsonPath("$[0].relationshipStatus").value("PAUSED"))
			.andExpect(jsonPath("$[0].workoutName").value("A"));
	}

	@Test
	void libraryWorkoutsNeverListed() throws Exception {
		AppUser coach = coach("c@x.test");
		jdbc.update("INSERT INTO workout (coach_id, name) VALUES (?, 'Library')", coach.getId());
		get(coach, "?from=2026-11-01&to=2026-11-30").andExpect(status().isOk()).andExpect(jsonPath("$", hasSize(0)));
	}

	@Test
	void newCoachDoesNotSeeOldCoachBookings() throws Exception {
		AppUser a = coach("a@x.test");
		AppUser b = coach("b@x.test");
		AppUser c = client(a, "k@x.test", "Ana", "Pop", RelationshipStatus.ENDED);
		fixtures.link(b, c, RelationshipStatus.ACTIVE);
		book(a, c, "2026-11-03", "Old");
		get(b, "?from=2026-11-01&to=2026-11-30").andExpect(status().isOk()).andExpect(jsonPath("$", hasSize(0)));
		get(a, "?from=2026-11-01&to=2026-11-30").andExpect(status().isOk()).andExpect(jsonPath("$", hasSize(0)));
	}

	@Test
	void roles() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser client = client(coach, "k@x.test", "Ana", "Pop", RelationshipStatus.ACTIVE);
		AppUser admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "ad@x.test");
		get(client, "?from=2026-11-01&to=2026-11-30").andExpect(status().isForbidden());
		get(admin, "?from=2026-11-01&to=2026-11-30").andExpect(status().isForbidden());
	}

}
