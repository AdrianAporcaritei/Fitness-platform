package com.anafitlab.backend.workout.repository;

import java.util.Optional;
import java.util.UUID;

import jakarta.persistence.LockModeType;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;

import com.anafitlab.backend.workout.entity.WorkoutPlan;

public interface WorkoutPlanRepository extends JpaRepository<WorkoutPlan, UUID> {

	Optional<WorkoutPlan> findByIdAndCoachId(UUID id, UUID coachId);

	@Lock(LockModeType.PESSIMISTIC_WRITE)
	Optional<WorkoutPlan> findForUpdateByIdAndCoachId(UUID id, UUID coachId);

}
