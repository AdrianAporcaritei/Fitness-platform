package com.anafitlab.backend.profile.dto;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;

import com.anafitlab.backend.profile.entity.ProgressMeasurement;

public record MeasurementResponse(UUID id, LocalDate measuredOn, BigDecimal weightKg, BigDecimal bodyFatPct,
		BigDecimal fatMassKg, BigDecimal musclePct, BigDecimal muscleMassKg, BigDecimal waistCm, BigDecimal hipsCm, BigDecimal chestCm, BigDecimal armCm, BigDecimal thighCm,
		String notes, AuthorResponse recordedBy, Instant createdAt, Instant updatedAt, boolean canEdit) {

	/**
	 * @param author the author, or null when unknown (deleted account)
	 * @param callerId the caller's user id
	 * @param canWrite whether the caller has write access to the client's data
	 */
	public static MeasurementResponse from(ProgressMeasurement m, AuthorResponse author, UUID callerId,
			boolean canWrite) {
		return new MeasurementResponse(m.getId(), m.getMeasuredOn(), m.getWeightKg(), m.getBodyFatPct(),
				m.getFatMassKg(), m.getMusclePct(), m.getMuscleMassKg(), m.getWaistCm(), m.getHipsCm(), m.getChestCm(), m.getArmCm(), m.getThighCm(), m.getNotes(), author,
				m.getCreatedAt(), m.getUpdatedAt(), canWrite && callerId.equals(m.getRecordedBy()));
	}

}
