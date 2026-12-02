package com.anafitlab.backend.nutrition.repository;

import java.util.List;
import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import com.anafitlab.backend.nutrition.entity.FoodDiaryEntry;
import com.anafitlab.backend.nutrition.entity.MealType;

public interface FoodDiaryEntryRepository extends JpaRepository<FoodDiaryEntry, UUID> {

	List<FoodDiaryEntry> findByDiaryIdOrderByMealTypeAscPositionAscLoggedAtAsc(UUID diaryId);

	List<FoodDiaryEntry> findByDiaryIdIn(java.util.Collection<UUID> diaryIds);

	long countByDiaryId(UUID diaryId);

	/** The highest position in a meal type of a diary, or -1 when it has none. */
	@Query("SELECT coalesce(max(e.position), -1) FROM FoodDiaryEntry e WHERE e.diaryId = :diaryId AND e.mealType = :mealType")
	int maxPosition(@Param("diaryId") UUID diaryId, @Param("mealType") MealType mealType);

}
