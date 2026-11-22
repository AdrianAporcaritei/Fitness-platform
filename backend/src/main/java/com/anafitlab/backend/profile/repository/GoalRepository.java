package com.anafitlab.backend.profile.repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;

import com.anafitlab.backend.profile.entity.Goal;
import com.anafitlab.backend.profile.entity.GoalStatus;

public interface GoalRepository extends JpaRepository<Goal, UUID> {

	List<Goal> findByClientId(UUID clientId);

	Optional<Goal> findFirstByClientIdAndStatusOrderByCreatedAtDesc(UUID clientId, GoalStatus status);

	Optional<Goal> findByIdAndClientId(UUID id, UUID clientId);

}
