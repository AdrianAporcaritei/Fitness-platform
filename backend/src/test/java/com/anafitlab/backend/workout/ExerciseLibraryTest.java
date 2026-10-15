package com.anafitlab.backend.workout;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.containsInAnyOrder;
import static org.hamcrest.Matchers.everyItem;
import static org.hamcrest.Matchers.hasItems;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.is;
import static org.hamcrest.Matchers.not;
import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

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

	private ResultActions send(MockHttpServletRequestBuilder request, AppUser actor, String json) throws Exception {
		request.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor));
		if (json != null) {
			request.contentType(MediaType.APPLICATION_JSON).content(json);
		}
		return mockMvc.perform(request);
	}

	private ResultActions create(AppUser actor, String json) throws Exception {
		return send(post("/api/v1/coach/exercises"), actor, json);
	}

	private ResultActions update(AppUser actor, Object id, String json) throws Exception {
		return send(put("/api/v1/coach/exercises/" + id), actor, json);
	}

	private ResultActions remove(AppUser actor, Object id) throws Exception {
		return send(delete("/api/v1/coach/exercises/" + id), actor, null);
	}

	private ResultActions duplicate(AppUser actor, Object id) throws Exception {
		return send(post("/api/v1/coach/exercises/" + id + "/duplicate"), actor, null);
	}

	private static final String VALID_BODY = "{\"name\":\"Sled Push\",\"primaryMuscleGroup\":\"QUADRICEPS\","
			+ "\"secondaryMuscleGroups\":[\"GLUTES\",\"CALVES\"],\"equipment\":\"OTHER\",\"instructions\":\"Drive.\"}";

	private ResultActions invalid(AppUser coach, String json, String field, String code) throws Exception {
		return create(coach, json).andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("VALIDATION_FAILED"))
			.andExpect(jsonPath("$.errors[0].field").value(field))
			.andExpect(jsonPath("$.errors[0].code").value(code));
	}

	@Test
	void searchTreatsBackslashLiterally() throws Exception {
		AppUser coach = coach("c@x.test");
		own(coach, "Up\\Down");
		list(coach, "q", "\\").andExpect(jsonPath("$.totalItems").value(1))
			.andExpect(jsonPath("$.items[0].name").value("Up\\Down"));
	}

	@Test
	void detailWithNonUuidIdIs400() throws Exception {
		detail(coach("c@x.test"), "not-a-uuid").andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("MALFORMED_REQUEST"));
	}

	@Test
	void createsOwnExercise() throws Exception {
		AppUser coach = coach("c@x.test");
		create(coach, VALID_BODY).andExpect(status().isCreated())
			.andExpect(jsonPath("$.name").value("Sled Push"))
			.andExpect(jsonPath("$.scope").value("MINE"))
			.andExpect(jsonPath("$.deleted").value(false))
			.andExpect(jsonPath("$.primaryMuscleGroup").value("QUADRICEPS"))
			.andExpect(jsonPath("$.secondaryMuscleGroups", contains("GLUTES", "CALVES")))
			.andExpect(jsonPath("$.equipment").value("OTHER"))
			.andExpect(jsonPath("$.instructions").value("Drive."));
		list(coach, "scope", "MINE").andExpect(jsonPath("$.items[*].name", contains("Sled Push")));
	}

	@Test
	void createTrimsNameAndDefaults() throws Exception {
		create(coach("c@x.test"), "{\"name\":\"  Sled Drag  \",\"primaryMuscleGroup\":\"BACK\"}")
			.andExpect(status().isCreated())
			.andExpect(jsonPath("$.name").value("Sled Drag"))
			.andExpect(jsonPath("$.secondaryMuscleGroups", hasSize(0)))
			.andExpect(jsonPath("$.instructions").value(""))
			.andExpect(jsonPath("$.equipment").value(nullValue()));
	}

	@Test
	void createRejectsInvalidInput() throws Exception {
		AppUser coach = coach("c@x.test");
		invalid(coach, "{\"name\":\"\",\"primaryMuscleGroup\":\"BACK\"}", "name", "REQUIRED");
		invalid(coach, "{\"name\":\"   \",\"primaryMuscleGroup\":\"BACK\"}", "name", "REQUIRED");
		invalid(coach, "{\"name\":\"" + "x".repeat(121) + "\",\"primaryMuscleGroup\":\"BACK\"}", "name", "TOO_LONG");
		invalid(coach, "{\"name\":\"Row\"}", "primaryMuscleGroup", "REQUIRED");
		invalid(coach, "{\"name\":\"Row\",\"primaryMuscleGroup\":\"BACK\",\"instructions\":\"" + "x".repeat(5001) + "\"}",
				"instructions", "TOO_LONG");
		invalid(coach, "{\"name\":\"Row\",\"primaryMuscleGroup\":\"CHEST\",\"secondaryMuscleGroups\":[\"CHEST\"]}",
				"secondaryMuscleGroups", "SECONDARY_INCLUDES_PRIMARY");
		invalid(coach, "{\"name\":\"Row\",\"primaryMuscleGroup\":\"BACK\",\"secondaryMuscleGroups\":[\"GLUTES\",\"GLUTES\"]}",
				"secondaryMuscleGroups", "DUPLICATE_VALUES");
		String nullEntry = create(coach,
				"{\"name\":\"Row\",\"primaryMuscleGroup\":\"BACK\",\"secondaryMuscleGroups\":[null]}")
			.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("VALIDATION_FAILED"))
			.andExpect(jsonPath("$.errors[0].code").value("REQUIRED"))
			.andReturn().getResponse().getContentAsString();
		assertTrue(((String) com.jayway.jsonpath.JsonPath.read(nullEntry, "$.errors[0].field")).startsWith("secondaryMuscleGroups"));
		create(coach, "{\"name\":\"Row\",\"primaryMuscleGroup\":\"NECK\"}").andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("MALFORMED_REQUEST"));
	}

	@Test
	void updatesOwnExercise() throws Exception {
		AppUser coach = coach("c@x.test");
		Exercise mine = own(coach, "Old");
		update(coach, mine.getId(), VALID_BODY).andExpect(status().isOk())
			.andExpect(jsonPath("$.id").value(mine.getId().toString()))
			.andExpect(jsonPath("$.name").value("Sled Push"))
			.andExpect(jsonPath("$.primaryMuscleGroup").value("QUADRICEPS"))
			.andExpect(jsonPath("$.secondaryMuscleGroups", contains("GLUTES", "CALVES")))
			.andExpect(jsonPath("$.equipment").value("OTHER"))
			.andExpect(jsonPath("$.instructions").value("Drive."));
		detail(coach, mine.getId()).andExpect(jsonPath("$.name").value("Sled Push"));
	}

	@Test
	void cannotChangeGlobal() throws Exception {
		AppUser coach = coach("c@x.test");
		update(coach, BENCH_PRESS_ID, VALID_BODY).andExpect(status().isForbidden())
			.andExpect(jsonPath("$.code").value("EXERCISE_READ_ONLY"));
		remove(coach, BENCH_PRESS_ID).andExpect(status().isForbidden())
			.andExpect(jsonPath("$.code").value("EXERCISE_READ_ONLY"));
		detail(coach, BENCH_PRESS_ID).andExpect(jsonPath("$.name").value("Barbell Bench Press"))
			.andExpect(jsonPath("$.deleted").value(false));
	}

	@Test
	void cannotTouchOtherCoachesExercise() throws Exception {
		AppUser coach = coach("c@x.test");
		Exercise theirs = own(coach("o@x.test"), "Theirs");
		update(coach, theirs.getId(), VALID_BODY).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("EXERCISE_NOT_FOUND"));
		remove(coach, theirs.getId()).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("EXERCISE_NOT_FOUND"));
		duplicate(coach, theirs.getId()).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("EXERCISE_NOT_FOUND"));
	}

	@Test
	void deleteIsSoft() throws Exception {
		AppUser coach = coach("c@x.test");
		Exercise mine = own(coach, "Doomed");
		remove(coach, mine.getId()).andExpect(status().isNoContent());
		list(coach, "scope", "MINE").andExpect(jsonPath("$.totalItems").value(0));
		detail(coach, mine.getId()).andExpect(status().isOk()).andExpect(jsonPath("$.deleted").value(true));
		remove(coach, mine.getId()).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("EXERCISE_NOT_FOUND"));
		update(coach, mine.getId(), VALID_BODY).andExpect(status().isNotFound());
		duplicate(coach, mine.getId()).andExpect(status().isNotFound());
	}

	@Test
	void duplicatesGlobal() throws Exception {
		AppUser coach = coach("c@x.test");
		duplicate(coach, BENCH_PRESS_ID).andExpect(status().isCreated())
			.andExpect(jsonPath("$.id").value(not(BENCH_PRESS_ID)))
			.andExpect(jsonPath("$.name").value("Barbell Bench Press (copy)"))
			.andExpect(jsonPath("$.scope").value("MINE"))
			.andExpect(jsonPath("$.primaryMuscleGroup").value("CHEST"))
			.andExpect(jsonPath("$.secondaryMuscleGroups", contains("TRICEPS", "SHOULDERS")))
			.andExpect(jsonPath("$.equipment").value("BARBELL"))
			.andExpect(jsonPath("$.instructions").value(
					com.jayway.jsonpath.JsonPath.read(detail(coach, BENCH_PRESS_ID).andReturn().getResponse().getContentAsString(),
							"$.instructions").toString()));
		list(coach, "scope", "MINE").andExpect(jsonPath("$.totalItems").value(1));
	}

	@Test
	void duplicatesOwnWithLongName() throws Exception {
		AppUser coach = coach("c@x.test");
		Exercise mine = own(coach, "b".repeat(118));
		String body = duplicate(coach, mine.getId()).andExpect(status().isCreated()).andReturn().getResponse()
			.getContentAsString();
		String name = com.jayway.jsonpath.JsonPath.read(body, "$.name");
		assertEquals(120, name.length());
		assertEquals("b".repeat(113) + " (copy)", name);
	}

	@Test
	void duplicateCopiesVideoUrl() throws Exception {
		AppUser coach = coach("c@x.test");
		Exercise mine = own(coach, "With Video");
		jdbc.update("UPDATE exercise SET video_url = ? WHERE id = ?", "https://v.test/a.mp4", mine.getId());
		String body = duplicate(coach, mine.getId()).andExpect(status().isCreated()).andReturn().getResponse()
			.getContentAsString();
		assertEquals("https://v.test/a.mp4", com.jayway.jsonpath.JsonPath.read(body, "$.videoUrl"));
	}

	@Test
	void clientCannotWrite() throws Exception {
		AppUser client = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "cl@x.test");
		create(client, VALID_BODY).andExpect(status().isForbidden()).andExpect(jsonPath("$.code").value("FORBIDDEN"));
	}

}
