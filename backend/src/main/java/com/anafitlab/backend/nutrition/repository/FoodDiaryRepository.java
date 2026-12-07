package com.anafitlab.backend.nutrition.repository;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;

import com.anafitlab.backend.nutrition.entity.FoodDiary;

import jakarta.persistence.LockModeType;

public interface FoodDiaryRepository extends JpaRepository<FoodDiary, UUID> {

	Optional<FoodDiary> findByClientIdAndDate(UUID clientId, LocalDate date);

	@Lock(LockModeType.PESSIMISTIC_WRITE)
	Optional<FoodDiary> findForUpdateByClientIdAndDate(UUID clientId, LocalDate date);

	List<FoodDiary> findByClientIdAndDateBetween(UUID clientId, LocalDate from, LocalDate to);

}
