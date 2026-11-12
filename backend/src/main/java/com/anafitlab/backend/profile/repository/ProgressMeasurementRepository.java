package com.anafitlab.backend.profile.repository;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;

import com.anafitlab.backend.profile.entity.ProgressMeasurement;

public interface ProgressMeasurementRepository extends JpaRepository<ProgressMeasurement, UUID> {

	List<ProgressMeasurement> findByClientIdOrderByMeasuredOnDescCreatedAtDesc(UUID clientId);

	List<ProgressMeasurement> findByClientIdAndMeasuredOnGreaterThanEqualOrderByMeasuredOnDescCreatedAtDesc(UUID clientId,
			LocalDate from);

	Optional<ProgressMeasurement> findByIdAndClientId(UUID id, UUID clientId);

}
