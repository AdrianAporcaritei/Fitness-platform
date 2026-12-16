package com.anafitlab.backend.review.repository;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;

import com.anafitlab.backend.review.entity.NutritionDayReview;

public interface NutritionDayReviewRepository extends JpaRepository<NutritionDayReview, UUID> {

	List<NutritionDayReview> findByClientIdAndDayOrderByCreatedAtAsc(UUID clientId, LocalDate day);

	Optional<NutritionDayReview> findByClientIdAndCoachIdAndDay(UUID clientId, UUID coachId, LocalDate day);

}
