package com.anafitlab.backend.profile.repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;

import com.anafitlab.backend.profile.entity.HealthNote;

public interface HealthNoteRepository extends JpaRepository<HealthNote, UUID> {

	List<HealthNote> findByClientId(UUID clientId);

	Optional<HealthNote> findByIdAndClientId(UUID id, UUID clientId);

}
