package com.anafitlab.backend.workout.repository;

import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;

import com.anafitlab.backend.workout.entity.Exercise;

public interface ExerciseRepository extends JpaRepository<Exercise, UUID> {

}
