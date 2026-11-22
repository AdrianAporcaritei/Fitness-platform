package com.anafitlab.backend.nutrition.repository;

import java.util.Optional;
import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import com.anafitlab.backend.nutrition.entity.MealPlanDay;

public interface MealPlanDayRepository extends JpaRepository<MealPlanDay, UUID> {

	/** The id of the client's plan holding the item (any coach's, any status); empty when there is none. */
	@Query("SELECT d.mealPlan.id FROM MealItem i JOIN i.meal m JOIN m.day d WHERE i.id = :itemId AND d.mealPlan.clientId = :clientId")
	Optional<UUID> planIdOfItem(UUID itemId, UUID clientId);

	/** The id of the client's plan holding the ingredient. */
	@Query("SELECT d.mealPlan.id FROM MealItemIngredient g JOIN g.mealItem i JOIN i.meal m JOIN m.day d WHERE g.id = :ingredientId AND d.mealPlan.clientId = :clientId")
	Optional<UUID> planIdOfIngredient(UUID ingredientId, UUID clientId);

	/** The id of the client's plan holding the meal. */
	@Query("SELECT d.mealPlan.id FROM Meal m JOIN m.day d WHERE m.id = :mealId AND d.mealPlan.clientId = :clientId")
	Optional<UUID> planIdOfMeal(UUID mealId, UUID clientId);

	/** One day of a plan, without loading the plan's other days. */
	@Query("SELECT d FROM MealPlanDay d WHERE d.mealPlan.id = :planId AND d.dayIndex = :dayIndex")
	Optional<MealPlanDay> findByPlanAndIndex(UUID planId, int dayIndex);

}
