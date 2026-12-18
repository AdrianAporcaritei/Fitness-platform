package com.anafitlab.backend.review.repository;

import java.time.LocalDate;
import java.util.Optional;
import java.util.UUID;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

import com.anafitlab.backend.review.entity.WeeklyReview;

public interface WeeklyReviewRepository extends JpaRepository<WeeklyReview, UUID> {

	Page<WeeklyReview> findByClientIdOrderByWeekStartDescCreatedAtDesc(UUID clientId, Pageable pageable);

	Optional<WeeklyReview> findByIdAndClientId(UUID id, UUID clientId);

	Optional<WeeklyReview> findByClientIdAndCoachIdAndWeekStart(UUID clientId, UUID coachId, LocalDate weekStart);

}
