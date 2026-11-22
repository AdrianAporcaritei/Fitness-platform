package com.anafitlab.backend.nutrition.repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;

import com.anafitlab.backend.nutrition.entity.MealPlan;

import jakarta.persistence.LockModeType;

public interface MealPlanRepository extends JpaRepository<MealPlan, UUID> {

	/** A coach's own template (client copies have a client id and are not found). */
	Optional<MealPlan> findByIdAndCoachIdAndClientIdIsNull(UUID id, UUID coachId);

	/** The same template, locked so concurrent day changes on it queue up. */
	@Lock(LockModeType.PESSIMISTIC_WRITE)
	Optional<MealPlan> findForUpdateByIdAndCoachIdAndClientIdIsNull(UUID id, UUID coachId);

	/** One client plan made by the coach, locked so end, delete and day changes on it queue up. */
	@Lock(LockModeType.PESSIMISTIC_WRITE)
	Optional<MealPlan> findForUpdateByIdAndClientIdAndCoachId(UUID id, UUID clientId, UUID coachId);

	/** A plan of this client, locked so concurrent edits of its rows queue up. */
	@Lock(LockModeType.PESSIMISTIC_WRITE)
	Optional<MealPlan> findForUpdateByIdAndClientId(UUID id, UUID clientId);

	/** Every plan assigned to the client, from any coach, newest start first. */
	List<MealPlan> findByClientIdOrderByStartDateDesc(UUID clientId);

}
