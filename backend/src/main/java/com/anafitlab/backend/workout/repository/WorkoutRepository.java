package com.anafitlab.backend.workout.repository;

import java.util.Optional;
import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;

import com.anafitlab.backend.workout.entity.Workout;

public interface WorkoutRepository extends JpaRepository<Workout, UUID> {

	Optional<Workout> findByIdAndCoachId(UUID id, UUID coachId);

}
