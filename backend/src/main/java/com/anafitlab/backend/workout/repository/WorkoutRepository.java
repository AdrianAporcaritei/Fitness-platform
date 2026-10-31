package com.anafitlab.backend.workout.repository;

import java.util.Optional;
import java.util.UUID;

import jakarta.persistence.LockModeType;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;

import com.anafitlab.backend.workout.entity.Workout;

public interface WorkoutRepository extends JpaRepository<Workout, UUID> {

	Optional<Workout> findByIdAndCoachIdAndClientIdIsNull(UUID id, UUID coachId);

	@Lock(LockModeType.PESSIMISTIC_WRITE)
	Optional<Workout> findForUpdateByIdAndCoachIdAndClientIdIsNull(UUID id, UUID coachId);

	Optional<Workout> findByIdAndCoachIdAndClientIdIsNotNull(UUID id, UUID coachId);

	@Lock(LockModeType.PESSIMISTIC_WRITE)
	Optional<Workout> findForUpdateByIdAndCoachIdAndClientIdIsNotNull(UUID id, UUID coachId);

}
