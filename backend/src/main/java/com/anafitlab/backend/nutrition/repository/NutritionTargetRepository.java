package com.anafitlab.backend.nutrition.repository;

import java.time.LocalDate;
import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import com.anafitlab.backend.nutrition.entity.NutritionTarget;

public interface NutritionTargetRepository extends JpaRepository<NutritionTarget, UUID> {

	List<NutritionTarget> findByClientIdOrderByValidFromDesc(UUID clientId);

	/** Every target of the clients, newest start first (resolve a day per client in Java). */
	List<NutritionTarget> findByClientIdInOrderByValidFromDesc(Collection<UUID> clientIds);

	/** The target in force on a day: the newest one that started on or before it. */
	Optional<NutritionTarget> findFirstByClientIdAndValidFromLessThanEqualOrderByValidFromDesc(UUID clientId,
			LocalDate date);

	/** Bulk delete; the database cascade removes their calculation rows. */
	@Modifying(flushAutomatically = true, clearAutomatically = true)
	@Query("DELETE FROM NutritionTarget t WHERE t.clientId = :clientId AND t.validFrom >= :date")
	int deleteStartingOnOrAfter(@Param("clientId") UUID clientId, @Param("date") LocalDate date);

}
