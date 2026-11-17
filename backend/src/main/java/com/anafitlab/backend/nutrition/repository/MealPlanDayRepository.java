package com.anafitlab.backend.nutrition.repository;

import java.util.Optional;
import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import com.anafitlab.backend.nutrition.entity.MealPlanDay;

public interface MealPlanDayRepository extends JpaRepository<MealPlanDay, UUID> {

	/** One day of a plan, without loading the plan's other days. */
	@Query("SELECT d FROM MealPlanDay d WHERE d.mealPlan.id = :planId AND d.dayIndex = :dayIndex")
	Optional<MealPlanDay> findByPlanAndIndex(UUID planId, int dayIndex);

}
