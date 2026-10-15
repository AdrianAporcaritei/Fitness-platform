package com.anafitlab.backend.workout;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.containsInAnyOrder;
import static org.hamcrest.Matchers.everyItem;
import static org.hamcrest.Matchers.hasItems;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.is;
import static org.hamcrest.Matchers.not;
import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.TestFixtures;
import com.anafitlab.backend.workout.entity.Equipment;
import com.anafitlab.backend.workout.entity.Exercise;
import com.anafitlab.backend.workout.entity.MuscleGroup;
import com.anafitlab.backend.workout.repository.ExerciseRepository;

class ExerciseLibraryTest extends IntegrationTestBase {

	private static final String BENCH_PRESS_ID = "e0000000-0000-4000-8000-000000000001";

	@Autowired
	MockMvc mockMvc;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	ExerciseRepository exercises;

	@Autowired
	JdbcTemplate jdbc;

	private AppUser coach(String email) {
		return fixtures.user(Role.COACH, UserStatus.ACTIVE, email);
	}

	private Exercise own(AppUser owner, String name) {
		Exercise e = new Exercise();
		e.setOwnerId(owner.getId());
		e.setName(name);
		e.setPrimaryMuscleGroup(MuscleGroup.CHEST);
		return exercises.save(e);
	}

	private ResultActions list(AppUser actor, String... params) throws Exception {
		MockHttpServletRequestBuilder request = get("/api/v1/coach/exercises").header(HttpHeaders.AUTHORIZATION,
				fixtures.bearer(actor));
		for (int i = 0; i < params.length; i += 2) {
			request.param(params[i], params[i + 1]);
		}
		return mockMvc.perform(request);
	}

	private ResultActions detail(AppUser actor, Object id) throws Exception {
		return mockMvc.perform(get("/api/v1/coach/exercises/" + id).header(HttpHeaders.AUTHORIZATION,
				fixtures.bearer(actor)));
	}

	@Test
	void requiresAuthentication() throws Exception {
		mockMvc.perform(get("/api/v1/coach/exercises")).andExpect(status().isUnauthorized());
	}

	@Test
	void clientAndAdminCannotList() throws Exception {
		AppUser client = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "cl@x.test");
		AppUser admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "ad@x.test");
		list(client).andExpect(status().isForbidden()).andExpect(jsonPath("$.code").value("FORBIDDEN"));
		list(admin).andExpect(status().isForbidden()).andExpect(jsonPath("$.code").value("FORBIDDEN"));
	}

	@Test
	void pendingCoachCanList() throws Exception {
		AppUser pending = fixtures.user(Role.COACH, UserStatus.PENDING, "p@x.test");
		list(pending).andExpect(status().isOk());
	}

	@Test
	void listsGlobalAndOwnOrderedByName() throws Exception {
		AppUser coach = coach("c@x.test");
		own(coach, "aardvark Row");
		list(coach).andExpect(status().isOk())
			.andExpect(jsonPath("$.totalItems").value(101))
			.andExpect(jsonPath("$.totalPages").value(6))
			.andExpect(jsonPath("$.items", hasSize(20)))
			.andExpect(jsonPath("$.items[0].name").value("aardvark Row"))
			.andExpect(jsonPath("$.items[0].scope").value("MINE"));
		String body = list(coach, "size", "100").andReturn().getResponse().getContentAsString();
		List<String> names = com.jayway.jsonpath.JsonPath.read(body, "$.items[*].name");
		// The database collation decides how punctuation and spaces sort, so compare with its own ordering.
		List<String> expected = jdbc.queryForList(
				"SELECT name FROM exercise WHERE owner_id IS NULL OR owner_id = ? ORDER BY lower(name), id LIMIT 100",
				String.class, coach.getId());
		assertEquals(expected, names);
	}

	@Test
	void neverListsOtherCoachesOrDeleted() throws Exception {
		AppUser coach = coach("c@x.test");
		AppUser other = coach("o@x.test");
		own(other, "Other Coach Move");
		Exercise deleted = own(coach, "My Deleted Move");
		deleted.setDeletedAt(Instant.now());
		exercises.save(deleted);
		own(coach, "My Live Move");
		list(coach, "scope", "ALL", "size", "100").andExpect(jsonPath("$.items[*].name", not(hasItem("Other Coach Move"))))
			.andExpect(jsonPath("$.items[*].name", not(hasItem("My Deleted Move"))))
			.andExpect(jsonPath("$.totalItems").value(101));
		list(coach, "scope", "MINE").andExpect(jsonPath("$.items[*].name", contains("My Live Move")));
	}

	@Test
	void scopeFilters() throws Exception {
		AppUser coach = coach("c@x.test");
		own(coach, "Mine One");
		list(coach, "scope", "GLOBAL", "size", "100").andExpect(jsonPath("$.totalItems").value(100))
			.andExpect(jsonPath("$.items[*].scope", everyItem(is("GLOBAL"))));
		list(coach, "scope", "MINE").andExpect(jsonPath("$.totalItems").value(1))
			.andExpect(jsonPath("$.items[0].name").value("Mine One"))
			.andExpect(jsonPath("$.items[0].scope").value("MINE"));
	}

	@Test
	void searchIsCaseInsensitiveSubstring() throws Exception {
		AppUser coach = coach("c@x.test");
		list(coach, "q", "SQUAT", "size", "100").andExpect(jsonPath("$.items[*].name", hasItems("Barbell Back Squat", "Goblet Squat")))
			.andExpect(jsonPath("$.items[*].name", not(hasItem("Leg Press"))));
	}

	@Test
	void searchTreatsWildcardsLiterally() throws Exception {
		AppUser coach = coach("c@x.test");
		own(coach, "100% Effort");
		list(coach, "q", "%").andExpect(jsonPath("$.totalItems").value(1))
			.andExpect(jsonPath("$.items[0].name").value("100% Effort"));
		list(coach, "q", "_").andExpect(jsonPath("$.totalItems").value(0));
	}

	@Test
	void muscleMatchesPrimaryOrSecondary() throws Exception {
		AppUser coach = coach("c@x.test");
		list(coach, "muscle", "GLUTES", "size", "100").andExpect(
				jsonPath("$.items[*].name", hasItems("Barbell Hip Thrust", "Barbell Back Squat")));
	}

	@Test
	void equipmentFilter() throws Exception {
		AppUser coach = coach("c@x.test");
		list(coach, "equipment", "KETTLEBELL").andExpect(
				jsonPath("$.items[*].name", containsInAnyOrder("Kettlebell Swing", "Kettlebell Clean and Press")));
	}

	@Test
	void paginates() throws Exception {
		AppUser coach = coach("c@x.test");
		list(coach, "size", "30", "page", "3").andExpect(jsonPath("$.items", hasSize(10)))
			.andExpect(jsonPath("$.totalPages").value(4))
			.andExpect(jsonPath("$.page").value(3))
			.andExpect(jsonPath("$.size").value(30));
	}

	@Test
	void rejectsBadParameters() throws Exception {
		AppUser coach = coach("c@x.test");
		list(coach, "size", "0").andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("VALIDATION_FAILED"))
			.andExpect(jsonPath("$.errors[0].field").value("size"))
			.andExpect(jsonPath("$.errors[0].code").value("MIN"));
		list(coach, "q", "x".repeat(101)).andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.errors[0].code").value("TOO_LONG"));
		list(coach, "muscle", "NECK").andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("MALFORMED_REQUEST"));
	}

	@Test
	void detailOfGlobalAndOwn() throws Exception {
		AppUser coach = coach("c@x.test");
		detail(coach, BENCH_PRESS_ID).andExpect(status().isOk())
			.andExpect(jsonPath("$.name").value("Barbell Bench Press"))
			.andExpect(jsonPath("$.scope").value("GLOBAL"))
			.andExpect(jsonPath("$.videoUrl").value(nullValue()))
			.andExpect(jsonPath("$.deleted").value(false))
			.andExpect(jsonPath("$.primaryMuscleGroup").value("CHEST"))
			.andExpect(jsonPath("$.secondaryMuscleGroups", contains("TRICEPS", "SHOULDERS")))
			.andExpect(jsonPath("$.equipment").value("BARBELL"));
		Exercise mine = own(coach, "Mine");
		mine.setEquipment(Equipment.CABLE);
		exercises.save(mine);
		detail(coach, mine.getId()).andExpect(status().isOk())
			.andExpect(jsonPath("$.scope").value("MINE"))
			.andExpect(jsonPath("$.equipment").value("CABLE"));
	}

	@Test
	void detailOfMyDeletedExercise() throws Exception {
		AppUser coach = coach("c@x.test");
		Exercise mine = own(coach, "Gone");
		mine.setDeletedAt(Instant.now());
		exercises.save(mine);
		detail(coach, mine.getId()).andExpect(status().isOk()).andExpect(jsonPath("$.deleted").value(true));
	}

	@Test
	void detailOfOtherCoachesOrUnknownIs404() throws Exception {
		AppUser coach = coach("c@x.test");
		Exercise theirs = own(coach("o@x.test"), "Theirs");
		detail(coach, theirs.getId()).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("EXERCISE_NOT_FOUND"));
		detail(coach, UUID.randomUUID()).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("EXERCISE_NOT_FOUND"));
	}

}
