package com.anafitlab.backend.nutrition.repository;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;

import com.anafitlab.backend.nutrition.entity.NutritionTarget;

public interface NutritionTargetRepository extends JpaRepository<NutritionTarget, UUID> {

	Optional<NutritionTarget> findByClientIdAndValidToIsNull(UUID clientId);

	List<NutritionTarget> findByClientIdOrderByValidFromDesc(UUID clientId);

	/** The target in force on a day: the newest one that started on or before it. */
	Optional<NutritionTarget> findFirstByClientIdAndValidFromLessThanEqualOrderByValidFromDesc(UUID clientId,
			LocalDate date);

}
