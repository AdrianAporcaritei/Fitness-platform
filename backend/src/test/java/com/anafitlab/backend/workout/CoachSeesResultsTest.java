package com.anafitlab.backend.workout;

import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.util.List;
import java.util.UUID;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;


/** The coach's calendar, booking detail and plan grid carry what the client did. Clock: 2026-01-15T10:00Z. */
class CoachSeesResultsTest extends ClientWorkoutFixtures {

	@BeforeEach
	void pair() {
		setUpPair();
	}

	@Test
	void calendarShowsMissedAndRating() throws Exception {
		UUID missed = workout(client, "Missed", "2026-01-14", null);
		UUID today = workout(client, "Today", "2026-01-15", null);
		UUID done = workout(client, "Done", "2026-01-13", null);
		act(done, "start", null).andExpect(status().isOk());
		for (UUID set : setIds(done)) {
			logSet(done, set, "{\"done\":true,\"actualReps\":10,\"actualWeightKg\":50}").andExpect(status().isOk());
		}
		act(done, "finish", "{\"rating\":4}").andExpect(status().isOk());

		getOk(coach, "/api/v1/coach/calendar?from=2026-01-01&to=2026-01-31")
			.andExpect(jsonPath("$[?(@.id=='" + missed + "')].missed").value(true))
			.andExpect(jsonPath("$[?(@.id=='" + missed + "')].rating").value(contains((Object) null)))
			.andExpect(jsonPath("$[?(@.id=='" + today + "')].missed").value(false))
			.andExpect(jsonPath("$[?(@.id=='" + done + "')].missed").value(false))
			.andExpect(jsonPath("$[?(@.id=='" + done + "')].rating").value(4));
	}

	@Test
	void bookingCarriesResults() throws Exception {
		UUID id = workout(client, "Push", "2026-01-15", null);
		act(id, "start", null).andExpect(status().isOk());
		List<UUID> sets = setIds(id);
		logSet(id, sets.get(0), "{\"done\":true,\"actualReps\":8,\"actualWeightKg\":52.5,\"actualRpe\":8.5}")
			.andExpect(status().isOk());
		act(id, "finish", "{\"perceivedExertion\":7,\"rating\":5,\"comment\":\"Felt strong\"}")
			.andExpect(status().isOk());

		getOk(coach, "/api/v1/coach/scheduled-workouts/" + id)
			.andExpect(jsonPath("$.status").value("COMPLETED"))
			.andExpect(jsonPath("$.startedAt").value("2026-01-15T10:00:00Z"))
			.andExpect(jsonPath("$.completedAt").value("2026-01-15T10:00:00Z"))
			.andExpect(jsonPath("$.clientNotes").value("Felt strong"))
			.andExpect(jsonPath("$.perceivedExertion").value(7))
			.andExpect(jsonPath("$.rating").value(5))
			.andExpect(jsonPath("$.missed").value(false))
			.andExpect(jsonPath("$.exercises[0].sets[0].actualReps").value(8))
			.andExpect(jsonPath("$.exercises[0].sets[0].actualWeightKg").value(52.5))
			.andExpect(jsonPath("$.exercises[0].sets[0].actualRpe").value(8.5))
			.andExpect(jsonPath("$.exercises[0].sets[0].completedAt").value("2026-01-15T10:00:00Z"))
			.andExpect(jsonPath("$.exercises[0].sets[1].actualReps").value(nullValue()))
			.andExpect(jsonPath("$.exercises[0].sets[1].completedAt").value(nullValue()));
	}

	@Test
	void plannedBookingHasNoResultsAndMissedFollowsClientDay() throws Exception {
		UUID id = workout(client, "Old", "2026-01-14", null);

		getOk(coach, "/api/v1/coach/scheduled-workouts/" + id)
			.andExpect(jsonPath("$.missed").value(true))
			.andExpect(jsonPath("$.startedAt").value(nullValue()))
			.andExpect(jsonPath("$.rating").value(nullValue()))
			.andExpect(jsonPath("$.perceivedExertion").value(nullValue()))
			.andExpect(jsonPath("$.exercises[0].sets[0].actualReps").value(nullValue()));
	}

	@Test
	void planGridShowsMissedAndRating() throws Exception {
		UUID plan = UUID.randomUUID();
		jdbc.update("INSERT INTO workout_plan (id, coach_id, name, weeks, client_id, start_date, status)"
				+ " VALUES (?, ?, 'Plan', 1, ?, '2026-01-12', 'ACTIVE')", plan, coach.getId(), client.getId());
		UUID missed = planWorkout(plan, "2026-01-12", 0);
		UUID done = planWorkout(plan, "2026-01-13", 1);
		UUID later = planWorkout(plan, "2026-01-16", 4);
		act(done, "start", null).andExpect(status().isOk());
		for (UUID set : setIds(done)) {
			logSet(done, set, "{\"done\":true,\"actualReps\":10}").andExpect(status().isOk());
		}
		act(done, "finish", "{\"rating\":3}").andExpect(status().isOk());

		getOk(coach, "/api/v1/coach/workout-plans/" + plan).andExpect(jsonPath("$.workouts", hasSize(3)))
			.andExpect(jsonPath("$.workouts[?(@.id=='" + missed + "')].missed").value(true))
			.andExpect(jsonPath("$.workouts[?(@.id=='" + missed + "')].rating").value(contains((Object) null)))
			.andExpect(jsonPath("$.workouts[?(@.id=='" + done + "')].missed").value(false))
			.andExpect(jsonPath("$.workouts[?(@.id=='" + done + "')].rating").value(3))
			.andExpect(jsonPath("$.workouts[?(@.id=='" + later + "')].missed").value(false));

		getOk(coach, "/api/v1/coach/workout-plans/" + plan + "/workouts/" + done)
			.andExpect(jsonPath("$.status").value("COMPLETED"))
			.andExpect(jsonPath("$.rating").value(3))
			.andExpect(jsonPath("$.completedAt").value("2026-01-15T10:00:00Z"))
			.andExpect(jsonPath("$.exercises[0].sets[0].actualReps").value(10));
		getOk(coach, "/api/v1/coach/workout-plans/" + plan + "/workouts/" + missed)
			.andExpect(jsonPath("$.missed").value(true))
			.andExpect(jsonPath("$.status").value("PLANNED"));
	}

	@Test
	void libraryAndTemplateWorkoutsHaveNoResults() throws Exception {
		String body = "{\"name\":\"Lib\",\"exercises\":[{\"exerciseId\":\"" + BENCH
				+ "\",\"sets\":[{\"setType\":\"WORKING\",\"reps\":10,\"weightKg\":50}]}]}";
		String libId = com.jayway.jsonpath.JsonPath.read(
				send(coach, org.springframework.http.HttpMethod.POST, "/api/v1/coach/workouts", body)
					.andExpect(status().isCreated())
					.andExpect(jsonPath("$.exercises[0].sets[0].actualReps").value(nullValue()))
					.andExpect(jsonPath("$.exercises[0].sets[0].completedAt").value(nullValue()))
					.andReturn().getResponse().getContentAsString(),
				"$.id");
		getOk(coach, "/api/v1/coach/workouts/" + libId)
			.andExpect(jsonPath("$.exercises[0].sets[0].actualWeightKg").value(nullValue()))
			.andExpect(jsonPath("$.exercises[0].sets[0].actualRpe").value(nullValue()));
	}

	private UUID planWorkout(UUID plan, String date, int dayIndex) {
		UUID id = workout(client, "W" + dayIndex, date, null);
		jdbc.update("UPDATE workout SET workout_plan_id = ?, day_index = ? WHERE id = ?", plan, dayIndex, id);
		return id;
	}

}
