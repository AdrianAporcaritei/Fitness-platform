package com.anafitlab.backend;

import static org.assertj.core.api.Assertions.assertThat;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.transaction.support.TransactionTemplate;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.RefreshToken;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.auth.repository.AppUserRepository;
import com.anafitlab.backend.auth.repository.RefreshTokenRepository;
import com.anafitlab.backend.client.entity.CoachProfile;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.client.repository.CoachClientRepository;
import com.anafitlab.backend.client.repository.CoachProfileRepository;
import com.anafitlab.backend.profile.entity.ActivityLevel;
import com.anafitlab.backend.profile.entity.BmrFormula;
import com.anafitlab.backend.profile.entity.ClientProfile;
import com.anafitlab.backend.profile.entity.Goal;
import com.anafitlab.backend.profile.entity.GoalStatus;
import com.anafitlab.backend.profile.entity.GoalType;
import com.anafitlab.backend.profile.entity.GoalUnit;
import com.anafitlab.backend.profile.entity.HealthNote;
import com.anafitlab.backend.profile.entity.HealthNoteType;
import com.anafitlab.backend.profile.entity.ProgressMeasurement;
import com.anafitlab.backend.profile.entity.Sex;
import com.anafitlab.backend.profile.repository.ClientProfileRepository;
import com.anafitlab.backend.profile.repository.GoalRepository;
import com.anafitlab.backend.profile.repository.HealthNoteRepository;
import com.anafitlab.backend.profile.repository.ProgressMeasurementRepository;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.TestFixtures;
import com.anafitlab.backend.workout.entity.Exercise;
import com.anafitlab.backend.workout.entity.Feedback;
import com.anafitlab.backend.workout.entity.MuscleGroup;
import com.anafitlab.backend.workout.entity.SetType;
import com.anafitlab.backend.workout.entity.Workout;
import com.anafitlab.backend.workout.entity.WorkoutExercise;
import com.anafitlab.backend.workout.entity.WorkoutSet;
import com.anafitlab.backend.workout.repository.ExerciseRepository;
import com.anafitlab.backend.workout.repository.FeedbackRepository;
import com.anafitlab.backend.workout.repository.WorkoutRepository;

class RepositoriesTest extends IntegrationTestBase {

	@Autowired TestFixtures fixtures;
	@Autowired AppUserRepository users;
	@Autowired CoachClientRepository links;
	@Autowired CoachProfileRepository profiles;
	@Autowired RefreshTokenRepository tokens;
	@Autowired ExerciseRepository exercises;
	@Autowired WorkoutRepository workouts;
	@Autowired FeedbackRepository feedbacks;
	@Autowired TransactionTemplate tx;
	@Autowired ClientProfileRepository clientProfiles;
	@Autowired HealthNoteRepository notes;
	@Autowired GoalRepository goals;
	@Autowired ProgressMeasurementRepository measurements;
	@Autowired org.springframework.jdbc.core.JdbcTemplate jdbc;

	@Test
	void userQueriesAndCurrentLinks() {
		AppUser coach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach@x.ro");
		AppUser client = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "client@x.ro");
		fixtures.link(coach, client, RelationshipStatus.ENDED);
		assertThat(links.findCurrentByClientId(client.getId())).isEmpty();
		fixtures.link(coach, client, RelationshipStatus.PAUSED);

		assertThat(users.findByEmail("coach@x.ro")).isPresent();
		assertThat(users.existsByEmail("nobody@x.ro")).isFalse();
		assertThat(users.existsByRole(Role.ADMIN)).isFalse();
		assertThat(links.findCurrentByClientId(client.getId())).isPresent();
		assertThat(links.findCurrentByCoachIdAndClientId(coach.getId(), client.getId())).isPresent();
	}

	@Test
	void coachProfileRoundTripsTextArray() {
		AppUser coach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach@x.ro");
		CoachProfile p = new CoachProfile();
		p.setUserId(coach.getId());
		p.setSpecializations(List.of("strength", "nutrition"));
		profiles.saveAndFlush(p);
		assertThat(profiles.findById(coach.getId()).orElseThrow().getSpecializations())
				.containsExactly("strength", "nutrition");
	}

	@Test
	void revokeQueriesOnlyTouchUnrevokedRows() {
		AppUser u = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "client@x.ro");
		UUID fam1 = UUID.randomUUID();
		UUID fam2 = UUID.randomUUID();
		save(u, "a", fam1);
		save(u, "b", fam2);
		Instant now = Instant.now();
		assertThat(revoked(() -> tokens.revokeAllForUserExceptFamily(u.getId(), fam1, now))).isEqualTo(1);
		assertThat(revoked(() -> tokens.revokeFamily(fam2, now))).isZero();
		assertThat(revoked(() -> tokens.revokeAllForUser(u.getId(), now))).isEqualTo(1);
	}

	private int revoked(java.util.function.IntSupplier op) {
		return tx.execute(s -> op.getAsInt());
	}

	private void save(AppUser u, String hash, UUID family) {
		RefreshToken t = new RefreshToken();
		t.setUserId(u.getId());
		t.setTokenHash(hash);
		t.setFamilyId(family);
		t.setExpiresAt(Instant.now().plusSeconds(3600));
		tokens.save(t);
	}

	@Test
	void clientProfileRoundTrips() {
		AppUser client = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "client@x.ro");
		ClientProfile p = new ClientProfile();
		p.setUserId(client.getId());
		p.setBirthDate(java.time.LocalDate.of(1990, 5, 1));
		p.setSex(Sex.FEMALE);
		p.setHeightCm(new java.math.BigDecimal("170.5"));
		p.setActivityLevel(ActivityLevel.MODERATE);
		p.setBmrFormula(BmrFormula.MIFFLIN_ST_JEOR);
		clientProfiles.saveAndFlush(p);

		ClientProfile loaded = clientProfiles.findById(client.getId()).orElseThrow();
		assertThat(loaded.getSex()).isEqualTo(Sex.FEMALE);
		assertThat(loaded.getHeightCm()).isEqualByComparingTo("170.5");
		assertThat(loaded.getDietaryPreference()).isNull();
		assertThat(loaded.getCreatedAt()).isNotNull();
	}

	@Test
	void healthNotesAndGoalsAreScopedToClient() {
		AppUser coach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach@x.ro");
		AppUser client = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "client@x.ro");
		AppUser other = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "other@x.ro");

		HealthNote n = new HealthNote();
		n.setClientId(client.getId());
		n.setType(HealthNoteType.INJURY);
		n.setDescription("knee");
		n.setActive(true);
		n.setCreatedBy(coach.getId());
		notes.saveAndFlush(n);

		Goal g = new Goal();
		g.setClientId(client.getId());
		g.setType(GoalType.WEIGHT_LOSS);
		g.setStartValue(new java.math.BigDecimal("80"));
		g.setTargetValue(new java.math.BigDecimal("72.5"));
		g.setUnit(GoalUnit.KG);
		g.setStatus(GoalStatus.ACTIVE);
		g.setSetBy(coach.getId());
		goals.saveAndFlush(g);

		assertThat(notes.findByClientId(client.getId())).hasSize(1);
		assertThat(notes.findByClientId(other.getId())).isEmpty();
		assertThat(notes.findByIdAndClientId(n.getId(), client.getId())).isPresent();
		assertThat(notes.findByIdAndClientId(n.getId(), other.getId())).isEmpty();
		assertThat(goals.findByClientId(client.getId())).hasSize(1);
		assertThat(goals.findByIdAndClientId(g.getId(), other.getId())).isEmpty();
		assertThat(goals.findByIdAndClientId(g.getId(), client.getId()).orElseThrow().getTargetValue())
				.isEqualByComparingTo("72.5");
	}

	@Test
	void exerciseRoundTripsSecondaryMuscleArray() {
		Exercise e = new Exercise();
		e.setName("Test lift");
		e.setPrimaryMuscleGroup(MuscleGroup.QUADRICEPS);
		e.setSecondaryMuscleGroups(List.of("GLUTES", "HAMSTRINGS"));
		e.setInstructions("");
		UUID id = exercises.saveAndFlush(e).getId();

		Exercise loaded = tx.execute(s -> exercises.findById(id).orElseThrow());

		assertThat(loaded.getSecondaryMuscleGroups()).containsExactly("GLUTES", "HAMSTRINGS");
		assertThat(loaded.isGlobal()).isTrue();
	}

	private WorkoutExercise workoutExercise(Workout w, int position, int... setNumbers) {
		WorkoutExercise we = new WorkoutExercise();
		we.setWorkout(w);
		we.setExerciseId(UUID.fromString("e0000000-0000-4000-8000-000000000001"));
		we.setPosition(position);
		for (int n : setNumbers) {
			WorkoutSet set = new WorkoutSet();
			set.setWorkoutExercise(we);
			set.setSetNumber(n);
			set.setSetType(SetType.WORKING);
			set.setPlannedReps(8);
			set.setPlannedRpe(new java.math.BigDecimal("7.5"));
			we.getSets().add(set);
		}
		return we;
	}

	@Test
	void workoutRoundTripsOrderedExercisesAndSets() {
		AppUser coach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach@x.ro");
		Workout w = new Workout();
		w.setCoachId(coach.getId());
		w.setName("Push");
		w.getExercises().add(workoutExercise(w, 2, 1));
		w.getExercises().add(workoutExercise(w, 1, 2, 1));
		UUID id = workouts.saveAndFlush(w).getId();

		tx.executeWithoutResult(s -> {
			Workout loaded = workouts.findLibrary(id, coach.getId()).orElseThrow();
			assertThat(workouts.findLibrary(id, UUID.randomUUID())).isEmpty();
			assertThat(loaded.getCreatedAt()).isNotNull();
			assertThat(loaded.getExercises()).extracting(WorkoutExercise::getPosition).containsExactly(1, 2);
			WorkoutExercise first = loaded.getExercises().get(0);
			assertThat(first.getSets()).extracting(WorkoutSet::getSetNumber).containsExactly(1, 2);
			assertThat(first.getSets().get(0).getPlannedRpe()).isEqualByComparingTo("7.5");
			assertThat(first.getSets().get(0).getPlannedWeightKg()).isNull();
		});
	}

	@Test
	void workoutExecutionFieldsAndFeedbackRoundTrip() {
		AppUser coach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach@x.ro");
		AppUser client = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "client@x.ro");
		Instant at = Instant.parse("2026-11-16T10:00:00Z");
		Workout w = new Workout();
		w.setCoachId(coach.getId());
		w.setName("Booked");
		w.setClientId(client.getId());
		w.setScheduledDate(java.time.LocalDate.parse("2026-11-16"));
		w.setStatus(com.anafitlab.backend.workout.entity.WorkoutStatus.COMPLETED);
		w.setStartedAt(at);
		w.setCompletedAt(at.plusSeconds(3600));
		w.setClientNotes("felt strong");
		w.setPerceivedExertion(8);
		w.getExercises().add(workoutExercise(w, 1, 1));
		UUID id = workouts.saveAndFlush(w).getId();
		feedbacks.saveAndFlush(new Feedback(id, client.getId(), coach.getId(), 5, at));

		tx.executeWithoutResult(s -> {
			Workout loaded = workouts.findById(id).orElseThrow();
			assertThat(loaded.getStartedAt()).isEqualTo(at);
			assertThat(loaded.getCompletedAt()).isEqualTo(at.plusSeconds(3600));
			assertThat(loaded.getClientNotes()).isEqualTo("felt strong");
			assertThat(loaded.getPerceivedExertion()).isEqualTo(8);
			WorkoutSet set = loaded.getExercises().get(0).getSets().get(0);
			assertThat(set.isDone()).isFalse();
			assertThat(set.getActualReps()).isNull();
		});
		assertThat(feedbacks.existsByWorkoutId(id)).isTrue();
		assertThat(feedbacks.findByWorkoutId(id)).get().extracting(Feedback::getRating).isEqualTo(5);
		assertThat(feedbacks.findByWorkoutIdIn(List.of(id))).hasSize(1);
		assertThat(feedbacks.existsByWorkoutId(UUID.randomUUID())).isFalse();
	}

	private UUID measurement(UUID client, LocalDate day, String weight, String createdAt) {
		ProgressMeasurement m = new ProgressMeasurement();
		m.setClientId(client);
		m.setRecordedBy(client);
		m.setMeasuredOn(day);
		m.setWeightKg(new BigDecimal(weight));
		UUID id = measurements.saveAndFlush(m).getId();
		jdbc.update("UPDATE progress_measurement SET created_at = ?::timestamptz WHERE id = ?", createdAt, id);
		return id;
	}

	@Test
	void measurementsOrderedAndFiltered() {
		AppUser client = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "client@x.ro");
		UUID id = client.getId();
		UUID nov1 = measurement(id, LocalDate.of(2026, 11, 1), "80.0", "2026-11-01T08:00:00Z");
		UUID older = measurement(id, LocalDate.of(2026, 11, 3), "79.0", "2026-11-03T08:00:00Z");
		UUID newer = measurement(id, LocalDate.of(2026, 11, 3), "78.5", "2026-11-03T18:00:00Z");

		assertThat(measurements.findByClientIdOrderByMeasuredOnDescCreatedAtDesc(id))
				.extracting(ProgressMeasurement::getId).containsExactly(newer, older, nov1);
		assertThat(measurements.findByClientIdAndMeasuredOnGreaterThanEqualOrderByMeasuredOnDescCreatedAtDesc(id,
				LocalDate.of(2026, 11, 2))).extracting(ProgressMeasurement::getId).containsExactly(newer, older);
		assertThat(measurements.findByIdAndClientId(newer, id)).isPresent();
		assertThat(measurements.findByIdAndClientId(newer, UUID.randomUUID())).isEmpty();
	}

}
