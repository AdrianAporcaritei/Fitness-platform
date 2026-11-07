package com.anafitlab.backend.workout.repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

import jakarta.persistence.LockModeType;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import com.anafitlab.backend.workout.entity.Workout;

public interface WorkoutRepository extends JpaRepository<Workout, UUID> {

	/** A coach's library workout: not a booking and not a plan workout. */
	@Query("SELECT w FROM Workout w WHERE w.id = :id AND w.coachId = :coachId"
			+ " AND w.clientId IS NULL AND w.workoutPlanId IS NULL")
	Optional<Workout> findLibrary(@Param("id") UUID id, @Param("coachId") UUID coachId);

	@Lock(LockModeType.PESSIMISTIC_WRITE)
	@Query("SELECT w FROM Workout w WHERE w.id = :id AND w.coachId = :coachId"
			+ " AND w.clientId IS NULL AND w.workoutPlanId IS NULL")
	Optional<Workout> findLibraryForUpdate(@Param("id") UUID id, @Param("coachId") UUID coachId);

	Optional<Workout> findByIdAndCoachIdAndClientIdIsNotNull(UUID id, UUID coachId);

	@Lock(LockModeType.PESSIMISTIC_WRITE)
	Optional<Workout> findForUpdateByIdAndCoachIdAndClientIdIsNotNull(UUID id, UUID coachId);

	/** The plan's workouts as full entities, in plan order (for copying). */
	List<Workout> findByWorkoutPlanIdOrderByDayIndexAscCreatedAtAscIdAsc(UUID planId);

	Optional<Workout> findByIdAndWorkoutPlanId(UUID id, UUID planId);

	@Lock(LockModeType.PESSIMISTIC_WRITE)
	Optional<Workout> findForUpdateByIdAndWorkoutPlanId(UUID id, UUID planId);

	long countByWorkoutPlanIdAndDayIndex(UUID planId, int dayIndex);

}
