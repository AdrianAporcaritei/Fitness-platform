package com.anafitlab.backend.nutrition.repository;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;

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

	/**
	 * The id of this coach's plan for the client with the latest start on or before the date (plans of one client
	 * never overlap, so it is the only one that can cover the date; the caller checks the end).
	 */
	@Query("SELECT p.id FROM MealPlan p WHERE p.clientId = :clientId AND p.coachId = :coachId AND p.startDate <= :date ORDER BY p.startDate DESC LIMIT 1")
	Optional<UUID> planIdStartingOnOrBefore(UUID clientId, UUID coachId, LocalDate date);

}
