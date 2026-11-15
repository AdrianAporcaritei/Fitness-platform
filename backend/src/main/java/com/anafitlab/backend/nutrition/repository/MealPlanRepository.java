package com.anafitlab.backend.nutrition.repository;

import java.util.Optional;
import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;

import com.anafitlab.backend.nutrition.entity.MealPlan;

public interface MealPlanRepository extends JpaRepository<MealPlan, UUID> {

	/** A coach's own template (client copies have a client id and are not found). */
	Optional<MealPlan> findByIdAndCoachIdAndClientIdIsNull(UUID id, UUID coachId);

}
