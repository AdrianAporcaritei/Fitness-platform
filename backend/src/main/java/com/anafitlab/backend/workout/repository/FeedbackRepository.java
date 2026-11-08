package com.anafitlab.backend.workout.repository;

import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;

import com.anafitlab.backend.workout.entity.Feedback;

public interface FeedbackRepository extends JpaRepository<Feedback, UUID> {

	Optional<Feedback> findByWorkoutId(UUID workoutId);

	boolean existsByWorkoutId(UUID workoutId);

	List<Feedback> findByWorkoutIdIn(Collection<UUID> workoutIds);

}
