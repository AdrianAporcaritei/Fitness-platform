package com.anafitlab.backend.workout;

import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.containsInAnyOrder;
import static org.hamcrest.Matchers.empty;
import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Instant;
import java.util.UUID;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.client.entity.RelationshipStatus;

/** The client's reads under /me/workouts. The test clock starts on 2026-01-15 (UTC). */
class ClientWorkoutListTest extends ClientWorkoutFixtures {

	private static final String ME = "/api/v1/me/workouts";

	@BeforeEach
	void pair() {
		setUpPair();
	}

	@Test
	void todayListsInProgressTodayAndMissed() throws Exception {
		UUID running = workout(client, "Running", "2026-01-14", null, "IN_PROGRESS", Instant.parse("2026-01-14T18:00:00Z"), BENCH);
		UUID second = workout(client, "Evening", "2026-01-15", "18:00", "PLANNED", null, BENCH);
		UUID first = workout(client, "Morning", "2026-01-15", "07:30", "PLANNED", null, BENCH);
		UUID untimed = workout(client, "Anytime", "2026-01-15", null, "PLANNED", null, BENCH);
		UUID late = workout(client, "Late", "2026-01-13", null, "PLANNED", null, BENCH);
		UUID later = workout(client, "Later", "2026-01-12", null, "PLANNED", null, BENCH);
		workout(client, "Tomorrow", "2026-01-16", null);
		workout(client, "Done today", "2026-01-15", null, "COMPLETED", Instant.parse("2026-01-15T08:00:00Z"), BENCH);

		getOk(client, ME + "/today")
			.andExpect(jsonPath("$.canAct").value(true))
			.andExpect(jsonPath("$.inProgress.id").value(running.toString()))
			.andExpect(jsonPath("$.inProgress.status").value("IN_PROGRESS"))
			.andExpect(jsonPath("$.inProgress.missed").value(false))
			.andExpect(jsonPath("$.today[*].id", contains(first.toString(), second.toString(), untimed.toString(),
					jdbcId("Done today"))))
			.andExpect(jsonPath("$.today[0].startTime").value("07:30"))
			.andExpect(jsonPath("$.today[0].durationMinutes").value(60))
			.andExpect(jsonPath("$.today[0].exerciseCount").value(1))
			.andExpect(jsonPath("$.today[0].setCount").value(2))
			.andExpect(jsonPath("$.today[0].doneSetCount").value(0))
			.andExpect(jsonPath("$.today[0].planName").value(org.hamcrest.Matchers.nullValue()))
			.andExpect(jsonPath("$.missed[*].id", contains(later.toString(), late.toString())))
			.andExpect(jsonPath("$.missed[0].missed").value(true));
	}

	private String jdbcId(String name) {
		return jdbc.queryForObject("SELECT id::text FROM workout WHERE name = ?", String.class, name);
	}

	@Test
	void todayIgnoresPreviousCoachInProgress() throws Exception {
		UUID old = workout(client, "Old coach", "2026-01-14", null, "IN_PROGRESS",
				Instant.parse("2026-01-14T18:00:00Z"), BENCH);
		getOk(client, ME + "/today").andExpect(jsonPath("$.inProgress.id").value(old.toString()));

		AppUser next = switchCoach();
		getOk(client, ME + "/today").andExpect(jsonPath("$.inProgress").value(org.hamcrest.Matchers.nullValue()));
		UUID current = workoutOf(next, "New coach", "2026-01-15");
		getOk(client, ME + "/today").andExpect(jsonPath("$.today[*].id", contains(current.toString())));

		act(current, "start", null).andExpect(status().isOk());
		getOk(client, ME + "/today")
			.andExpect(jsonPath("$.inProgress.id").value(current.toString()))
			.andExpect(jsonPath("$.today", empty()));

		// With no current coach at all there is no in-progress workout.
		jdbc.update("UPDATE coach_client SET status = 'ENDED' WHERE client_id = ?", client.getId());
		getOk(client, ME + "/today").andExpect(jsonPath("$.inProgress").value(org.hamcrest.Matchers.nullValue()));
	}

	@Test
	void todayAndMissedListOnlyCurrentCoachWorkouts() throws Exception {
		UUID oldToday = workout(client, "Old today", "2026-01-15", null);
		UUID oldMissed = workout(client, "Old missed", "2026-01-12", null);
		AppUser next = switchCoach();
		UUID current = workoutOf(next, "New today", "2026-01-15");
		UUID currentMissed = workoutOf(next, "New missed", "2026-01-13");

		// The earlier coach's work is frozen: Home offers no Start / Skip on it, so it is not listed there.
		getOk(client, ME + "/today")
			.andExpect(jsonPath("$.canAct").value(true))
			.andExpect(jsonPath("$.today[*].id", contains(current.toString())))
			.andExpect(jsonPath("$.missed[*].id", contains(currentMissed.toString())));

		// With no current coach nothing can be acted on, and Home lists every workout read-only as before.
		jdbc.update("UPDATE coach_client SET status = 'ENDED' WHERE client_id = ?", client.getId());
		getOk(client, ME + "/today")
			.andExpect(jsonPath("$.canAct").value(false))
			.andExpect(jsonPath("$.today[*].id", containsInAnyOrder(oldToday.toString(), current.toString())))
			.andExpect(jsonPath("$.missed[*].id", contains(oldMissed.toString(), currentMissed.toString())));
	}

	@Test
	void upcomingAndHistoryListOnlyCurrentCoachWorkouts() throws Exception {
		UUID oldUpcoming = workout(client, "Old upcoming", "2026-01-20", null);
		UUID oldDone = workout(client, "Old done", "2026-01-05", null, "COMPLETED", Instant.parse("2026-01-05T10:00:00Z"), BENCH);
		UUID oldSkipped = workout(client, "Old skipped", "2026-01-06", null, "SKIPPED", null, BENCH);
		AppUser next = switchCoach();
		UUID newUpcoming = workoutOf(next, "New upcoming", "2026-01-21");
		UUID newDone = workout(client, "New done", "2026-01-12", null, "COMPLETED", Instant.parse("2026-01-12T10:00:00Z"), BENCH);
		UUID newSkipped = workout(client, "New skipped", "2026-01-13", null, "SKIPPED", null, BENCH);
		jdbc.update("UPDATE workout SET coach_id = ? WHERE id IN (?, ?)", next.getId(), newDone, newSkipped);

		getOk(client, ME + "/upcoming")
			.andExpect(jsonPath("$.items[*].id", contains(newUpcoming.toString())))
			.andExpect(jsonPath("$.totalItems").value(1));
		getOk(client, ME + "/history")
			.andExpect(jsonPath("$.items[*].id", containsInAnyOrder(newDone.toString(), newSkipped.toString())))
			.andExpect(jsonPath("$.totalItems").value(2));

		// With no current coach every workout is listed read-only.
		jdbc.update("UPDATE coach_client SET status = 'ENDED' WHERE client_id = ?", client.getId());
		getOk(client, ME + "/upcoming")
			.andExpect(jsonPath("$.items[*].id", containsInAnyOrder(oldUpcoming.toString(), newUpcoming.toString())))
			.andExpect(jsonPath("$.totalItems").value(2));
		getOk(client, ME + "/history")
			.andExpect(jsonPath("$.items[*].id", containsInAnyOrder(oldDone.toString(), oldSkipped.toString(),
					newDone.toString(), newSkipped.toString())))
			.andExpect(jsonPath("$.totalItems").value(4));
	}

	@Test
	void missedWindowIs14Days() throws Exception {
		UUID in = workout(client, "In", "2026-01-01", null);
		workout(client, "Out", "2025-12-31", null);

		getOk(client, ME + "/today").andExpect(jsonPath("$.missed[*].id", contains(in.toString())));
	}

	@Test
	void missedUsesClientTimezone() throws Exception {
		jdbc.update("UPDATE app_user SET timezone = 'Europe/Bucharest' WHERE id = ?", client.getId());
		clock.set(Instant.parse("2026-11-16T22:30:00Z"));
		UUID yesterday = workout(client, "Sixteenth", "2026-11-16", null);
		UUID today = workout(client, "Seventeenth", "2026-11-17", null);

		getOk(client, ME + "/today")
			.andExpect(jsonPath("$.today[*].id", contains(today.toString())))
			.andExpect(jsonPath("$.missed[*].id", contains(yesterday.toString())));

		// A UTC client is still on the 16th.
		jdbc.update("UPDATE app_user SET timezone = 'UTC' WHERE id = ?", client.getId());
		getOk(client, ME + "/today")
			.andExpect(jsonPath("$.today[*].id", contains(yesterday.toString())))
			.andExpect(jsonPath("$.missed", empty()));
	}

	@Test
	void upcomingPagedByDateThenTime() throws Exception {
		workout(client, "Today", "2026-01-15", null);
		UUID a = workout(client, "A", "2026-01-16", "09:00");
		UUID b = workout(client, "B", "2026-01-16", "18:00");
		UUID c = workout(client, "C", "2026-01-16", null);
		UUID d = workout(client, "D", "2026-01-20", null);
		workout(client, "Done", "2026-01-17", null, "COMPLETED", Instant.parse("2026-01-10T10:00:00Z"), BENCH);

		getOk(client, ME + "/upcoming?page=0&size=3")
			.andExpect(jsonPath("$.items[*].id", contains(a.toString(), b.toString(), c.toString())))
			.andExpect(jsonPath("$.page").value(0))
			.andExpect(jsonPath("$.size").value(3))
			.andExpect(jsonPath("$.totalItems").value(4))
			.andExpect(jsonPath("$.totalPages").value(2));
		getOk(client, ME + "/upcoming?page=1&size=3")
			.andExpect(jsonPath("$.items[*].id", contains(d.toString())));
		get(client, ME + "/upcoming?size=0").andExpect(status().isBadRequest());
	}

	@Test
	void historyNewestFirstWithStatusEffortAndRating() throws Exception {
		UUID old = workout(client, "Old", "2026-01-05", null, "COMPLETED", Instant.parse("2026-01-05T10:00:00Z"), BENCH);
		UUID recent = workout(client, "Recent", "2026-01-12", null, "COMPLETED", Instant.parse("2026-01-12T10:00:00Z"), BENCH);
		UUID skipped = workout(client, "Skipped", "2026-01-08", null, "SKIPPED", null, BENCH);
		jdbc.update("UPDATE workout SET updated_at = '2026-01-14T09:00:00Z' WHERE id = ?", skipped);
		workout(client, "Planned", "2026-01-13", null);
		tick(recent, 1, 1, 10, "50", null);
		jdbc.update("UPDATE workout SET perceived_exertion = 8 WHERE id = ?", recent);
		jdbc.update("INSERT INTO feedback (workout_id, client_id, coach_id, rating) VALUES (?, ?, ?, 4)", recent,
				client.getId(), coach.getId());

		getOk(client, ME + "/history")
			.andExpect(jsonPath("$.items[*].id", contains(skipped.toString(), recent.toString(), old.toString())))
			.andExpect(jsonPath("$.items[0].status").value("SKIPPED"))
			.andExpect(jsonPath("$.items[1].status").value("COMPLETED"))
			.andExpect(jsonPath("$.items[1].perceivedExertion").value(8))
			.andExpect(jsonPath("$.items[1].rating").value(4))
			.andExpect(jsonPath("$.items[1].doneSetCount").value(1))
			.andExpect(jsonPath("$.items[1].setCount").value(2))
			.andExpect(jsonPath("$.items[2].rating").value(org.hamcrest.Matchers.nullValue()))
			.andExpect(jsonPath("$.totalItems").value(3));
	}

	@Test
	void detailHasExercisesSetsAndNames() throws Exception {
		UUID id = workout(client, "Push", "2026-01-15", "07:30", "IN_PROGRESS", Instant.parse("2026-01-15T09:00:00Z"),
				BENCH, INCLINE);
		tick(id, 1, 1, 9, "52.5", "8.5");

		getOk(client, ME + "/" + id)
			.andExpect(jsonPath("$.id").value(id.toString()))
			.andExpect(jsonPath("$.canAct").value(true))
			.andExpect(jsonPath("$.startedAt").value("2026-01-15T09:00:00Z"))
			.andExpect(jsonPath("$.exerciseCount").value(2))
			.andExpect(jsonPath("$.setCount").value(4))
			.andExpect(jsonPath("$.doneSetCount").value(1))
			.andExpect(jsonPath("$.exercises", hasSize(2)))
			.andExpect(jsonPath("$.exercises[0].exerciseName").value("Barbell Bench Press"))
			.andExpect(jsonPath("$.exercises[1].exerciseName").value("Incline Barbell Bench Press"))
			.andExpect(jsonPath("$.exercises[0].position").value(1))
			.andExpect(jsonPath("$.exercises[0].lastTime").value(org.hamcrest.Matchers.nullValue()))
			.andExpect(jsonPath("$.exercises[0].sets[0].done").value(true))
			.andExpect(jsonPath("$.exercises[0].sets[0].setNumber").value(1))
			.andExpect(jsonPath("$.exercises[0].sets[0].plannedReps").value(10))
			.andExpect(jsonPath("$.exercises[0].sets[0].actualReps").value(9))
			.andExpect(jsonPath("$.exercises[0].sets[0].actualWeightKg").value(52.5))
			.andExpect(jsonPath("$.exercises[0].sets[0].actualRpe").value(8.5))
			.andExpect(jsonPath("$.exercises[0].sets[1].done").value(false))
			.andExpect(jsonPath("$.exercises[0].sets[1].actualReps").value(org.hamcrest.Matchers.nullValue()));
	}

	@Test
	void onlyOwnWorkouts() throws Exception {
		AppUser other = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "o@x.test", "Other", "Client");
		fixtures.link(coach, other, RelationshipStatus.ACTIVE);
		UUID theirs = workout(other, "Theirs", "2026-01-15", null);
		UUID mine = workout(client, "Mine", "2026-01-15", null);
		UUID library = UUID.randomUUID();
		jdbc.update("INSERT INTO workout (id, coach_id, name) VALUES (?, ?, 'Library')", library, coach.getId());
		UUID template = UUID.randomUUID();
		jdbc.update("INSERT INTO workout_plan (id, coach_id, name) VALUES (?, ?, 'Template')", template, coach.getId());
		jdbc.update("INSERT INTO workout (id, coach_id, name, workout_plan_id, day_index) VALUES (gen_random_uuid(), ?, 'Template workout', ?, 0)",
				coach.getId(), template);

		getOk(client, ME + "/today").andExpect(jsonPath("$.today[*].id", contains(mine.toString())));
		getOk(client, ME + "/upcoming").andExpect(jsonPath("$.items", empty()));
		get(client, ME + "/" + theirs).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("WORKOUT_NOT_FOUND"));
		get(client, ME + "/" + library).andExpect(status().isNotFound())
			.andExpect(jsonPath("$.code").value("WORKOUT_NOT_FOUND"));
		get(client, ME + "/" + UUID.randomUUID()).andExpect(status().isNotFound());
	}

	@Test
	void planNameShowsForClientPlanWorkouts() throws Exception {
		UUID plan = UUID.randomUUID();
		jdbc.update("INSERT INTO workout_plan (id, coach_id, name, client_id, start_date, status)"
				+ " VALUES (?, ?, 'Strength block', ?, DATE '2026-01-12', 'ACTIVE')", plan, coach.getId(), client.getId());
		UUID id = workout(client, "Day one", "2026-01-15", null);
		jdbc.update("UPDATE workout SET workout_plan_id = ?, day_index = 3 WHERE id = ?", plan, id);

		getOk(client, ME + "/today").andExpect(jsonPath("$.today[0].planName").value("Strength block"));
		getOk(client, ME + "/" + id).andExpect(jsonPath("$.planName").value("Strength block"));
	}

	@Test
	void coachAndAdminForbidden() throws Exception {
		AppUser admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "a@x.test");
		get(coach, ME + "/today").andExpect(status().isForbidden());
		get(admin, ME + "/today").andExpect(status().isForbidden());
		get(coach, ME + "/" + UUID.randomUUID()).andExpect(status().isForbidden());
		mockMvc.perform(org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get(ME + "/today"))
			.andExpect(status().isUnauthorized());
	}

	@Test
	void readsWorkWhenPausedOrEnded() throws Exception {
		UUID id = workout(client, "Push", "2026-01-15", null);
		for (RelationshipStatus relationship : new RelationshipStatus[] { RelationshipStatus.PAUSED, RelationshipStatus.ENDED }) {
			jdbc.update("UPDATE coach_client SET status = ? WHERE client_id = ?", relationship.name(), client.getId());
			getOk(client, ME + "/today").andExpect(jsonPath("$.canAct").value(false))
				.andExpect(jsonPath("$.today", hasSize(1)));
			getOk(client, ME + "/" + id).andExpect(jsonPath("$.canAct").value(false));
		}
	}

}
