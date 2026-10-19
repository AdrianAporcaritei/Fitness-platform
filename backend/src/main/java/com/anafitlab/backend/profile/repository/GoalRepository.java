package com.anafitlab.backend.profile.repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;

import com.anafitlab.backend.profile.entity.Goal;

public interface GoalRepository extends JpaRepository<Goal, UUID> {

	List<Goal> findByClientId(UUID clientId);

	Optional<Goal> findByIdAndClientId(UUID id, UUID clientId);

}
