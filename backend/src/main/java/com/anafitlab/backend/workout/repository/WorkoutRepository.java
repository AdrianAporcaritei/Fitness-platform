package com.anafitlab.backend.workout.repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

import jakarta.persistence.LockModeType;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import com.anafitlab.backend.workout.entity.Workout;
import com.anafitlab.backend.workout.entity.WorkoutStatus;

public interface WorkoutRepository extends JpaRepository<Workout, UUID> {

	/** A coach's library workout: not a booking and not a plan workout. */
	@Query("SELECT w FROM Workout w WHERE w.id = :id AND w.coachId = :coachId"
			+ " AND w.clientId IS NULL AND w.workoutPlanId IS NULL")
	Optional<Workout> findLibrary(@Param("id") UUID id, @Param("coachId") UUID coachId);

	@Lock(LockModeType.PESSIMISTIC_WRITE)
	@Query("SELECT w FROM Workout w WHERE w.id = :id AND w.coachId = :coachId"
			+ " AND w.clientId IS NULL AND w.workoutPlanId IS NULL")
	Optional<Workout> findLibraryForUpdate(@Param("id") UUID id, @Param("coachId") UUID coachId);

	/** A dated workout of the client (a booking or client-plan workout); empty for anyone else's or a library one. */
	Optional<Workout> findByIdAndClientId(UUID id, UUID clientId);

	@Lock(LockModeType.PESSIMISTIC_WRITE)
	Optional<Workout> findForUpdateByIdAndClientId(UUID id, UUID clientId);

	boolean existsByClientIdAndCoachIdAndStatus(UUID clientId, UUID coachId, WorkoutStatus status);

	Optional<Workout> findByIdAndCoachIdAndClientIdIsNotNull(UUID id, UUID coachId);

	@Lock(LockModeType.PESSIMISTIC_WRITE)
	Optional<Workout> findForUpdateByIdAndCoachIdAndClientIdIsNotNull(UUID id, UUID coachId);

	/** Which client and plan a dated workout belongs to, read without loading (or locking) the workout. */
	interface DatedWorkoutRef {

		UUID getClientId();

		/** Null for a plain booking. */
		UUID getWorkoutPlanId();

	}

	Optional<DatedWorkoutRef> findRefByIdAndCoachIdAndClientIdIsNotNull(UUID id, UUID coachId);

	/** The plan's workouts as full entities, in plan order (for copying). */
	List<Workout> findByWorkoutPlanIdOrderByDayIndexAscCreatedAtAscIdAsc(UUID planId);

	Optional<Workout> findByIdAndWorkoutPlanId(UUID id, UUID planId);

	@Lock(LockModeType.PESSIMISTIC_WRITE)
	Optional<Workout> findForUpdateByIdAndWorkoutPlanId(UUID id, UUID planId);

	long countByWorkoutPlanIdAndDayIndex(UUID planId, int dayIndex);

	/** The plan's workouts on the day range, in plan order (for copying a week). */
	List<Workout> findByWorkoutPlanIdAndDayIndexBetweenOrderByDayIndexAscCreatedAtAscIdAsc(UUID planId, int from,
			int to);

	/** Deletes the plan's workouts on the day range; exercises and sets go by ON DELETE CASCADE. */
	@Modifying(flushAutomatically = true, clearAutomatically = true)
	@Query("DELETE FROM Workout w WHERE w.workoutPlanId = :planId AND w.dayIndex BETWEEN :from AND :to")
	void deleteDays(@Param("planId") UUID planId, @Param("from") int from, @Param("to") int to);

	/**
	 * Shifts the plan's workouts from a day on by {@code by} days; a client plan's dates move with them
	 * (a template's null dates stay null).
	 */
	@Modifying(flushAutomatically = true, clearAutomatically = true)
	@Query(value = "UPDATE workout SET day_index = day_index + :by, scheduled_date = scheduled_date + :by"
			+ " WHERE workout_plan_id = :planId AND day_index >= :from", nativeQuery = true)
	void shiftDays(@Param("planId") UUID planId, @Param("from") int from, @Param("by") int by);

	/** True when a workout of the plan from the day on has a status other than the given one. */
	boolean existsByWorkoutPlanIdAndDayIndexGreaterThanEqualAndStatusNot(UUID planId, int dayIndex,
			WorkoutStatus status);

	/**
	 * Locks every workout row of the plan (in id order). A coach write that checks the statuses and then bulk
	 * updates or deletes the plan's workouts takes this first, so a client's start that holds a row commits before
	 * the check reads it.
	 */
	@Query(value = "SELECT id FROM workout WHERE workout_plan_id = :planId ORDER BY id FOR UPDATE", nativeQuery = true)
	List<UUID> lockByWorkoutPlanId(@Param("planId") UUID planId);

	/** True when a workout of the plan has a status other than the given one. */
	boolean existsByWorkoutPlanIdAndStatusNot(UUID planId, WorkoutStatus status);

	/** Deletes the plan's PLANNED workouts dated on or after the day; exercises and sets go by cascade. */
	@Modifying(flushAutomatically = true, clearAutomatically = true)
	@Query("DELETE FROM Workout w WHERE w.workoutPlanId = :planId AND w.status = 'PLANNED'"
			+ " AND w.scheduledDate >= :from")
	void deletePlannedFrom(@Param("planId") UUID planId, @Param("from") java.time.LocalDate from);

	/** Re-dates every workout of a client plan from a new start date. */
	@Modifying(flushAutomatically = true, clearAutomatically = true)
	@Query(value = "UPDATE workout SET scheduled_date = CAST(:start AS date) + day_index"
			+ " WHERE workout_plan_id = :planId", nativeQuery = true)
	void restartDates(@Param("planId") UUID planId, @Param("start") java.time.LocalDate start);

}
