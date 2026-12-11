package com.anafitlab.backend.profile.service;

import java.math.RoundingMode;
import java.time.LocalDate;
import java.util.Collections;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.client.service.ClientAccessPolicy;
import com.anafitlab.backend.common.audit.AuditEntityType;
import com.anafitlab.backend.common.audit.AuditEvent;
import com.anafitlab.backend.common.audit.AuditLog;
import com.anafitlab.backend.common.audit.ChangedFields;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.error.FieldValidationException;
import com.anafitlab.backend.common.error.FieldValidationException.FieldViolation;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.profile.dto.AuthorResponse;
import com.anafitlab.backend.profile.dto.MeasurementListResponse;
import com.anafitlab.backend.profile.dto.MeasurementResponse;
import com.anafitlab.backend.profile.dto.SaveMeasurementRequest;
import com.anafitlab.backend.profile.entity.ProgressMeasurement;
import com.anafitlab.backend.profile.repository.ProgressMeasurementRepository;

@Service
public class MeasurementService {

	private final ClientAccessPolicy policy;
	private final ProgressMeasurementRepository measurements;
	private final AuthorLookup authors;
	private final ClientToday clientToday;
	private final AuditLog audit;

	MeasurementService(ClientAccessPolicy policy, ProgressMeasurementRepository measurements, AuthorLookup authors,
			ClientToday clientToday, AuditLog audit) {
		this.policy = policy;
		this.measurements = measurements;
		this.authors = authors;
		this.clientToday = clientToday;
		this.audit = audit;
	}

	/** Newest day first, then newest entry first; {@code from} (nullable) is inclusive. */
	@Transactional(readOnly = true)
	public MeasurementListResponse list(CurrentUser current, UUID clientId, LocalDate from) {
		policy.requireReadAccess(current, clientId);
		boolean canWrite = policy.canWrite(current, clientId);
		List<ProgressMeasurement> found = from == null
				? measurements.findByClientIdOrderByMeasuredOnDescCreatedAtDesc(clientId)
				: measurements.findByClientIdAndMeasuredOnGreaterThanEqualOrderByMeasuredOnDescCreatedAtDesc(clientId,
						from);
		Map<UUID, AuthorResponse> byId = authors.byIds(found.stream().map(ProgressMeasurement::getRecordedBy).toList());
		return new MeasurementListResponse(found.stream()
			.map(m -> MeasurementResponse.from(m, byId.get(m.getRecordedBy()), current.id(), canWrite))
			.toList());
	}

	/**
	 * The latest weigh-in with a weight on or before {@code date}, and its change against the latest weigh-in on or
	 * before 30 days earlier than it (null change when there is none). No access check: the caller checks.
	 */
	@Transactional(readOnly = true)
	public Optional<WeightOn> weightOn(UUID clientId, LocalDate date) {
		return measurements
			.findFirstByClientIdAndWeightKgIsNotNullAndMeasuredOnLessThanEqualOrderByMeasuredOnDescCreatedAtDesc(
					clientId, date)
			.map(latest -> {
				ProgressMeasurement earlier = measurements
					.findFirstByClientIdAndWeightKgIsNotNullAndMeasuredOnLessThanEqualOrderByMeasuredOnDescCreatedAtDesc(
							clientId, latest.getMeasuredOn().minusDays(30))
					.orElse(null);
				return new WeightOn(latest.getWeightKg(), latest.getMeasuredOn(),
						earlier == null ? null
								: latest.getWeightKg().subtract(earlier.getWeightKg()).setScale(1, RoundingMode.HALF_UP),
						earlier == null ? null : earlier.getMeasuredOn());
			});
	}

	@Transactional
	public MeasurementResponse create(CurrentUser current, UUID clientId, SaveMeasurementRequest request) {
		policy.requireWriteAccess(current, clientId);
		validate(clientId, request);
		ProgressMeasurement measurement = new ProgressMeasurement();
		measurement.setClientId(clientId);
		measurement.setRecordedBy(current.id());
		apply(measurement, request);
		ProgressMeasurement saved = measurements.saveAndFlush(measurement);
		audit.record(current.id(), AuditEvent.created(AuditEntityType.PROGRESS_MEASUREMENT, saved.getId(), clientId));
		return respond(saved, current);
	}

	/** Full replacement; author only. */
	@Transactional
	public MeasurementResponse update(CurrentUser current, UUID clientId, UUID id, SaveMeasurementRequest request) {
		policy.requireWriteAccess(current, clientId);
		ProgressMeasurement measurement = findOwned(current, clientId, id);
		validate(clientId, request);
		List<String> changed = ChangedFields.start()
			.compare("measuredOn", measurement.getMeasuredOn(), request.measuredOn())
			.compare("weightKg", measurement.getWeightKg(), request.weightKg())
			.compare("bodyFatPct", measurement.getBodyFatPct(), request.bodyFatPct())
			.compare("fatMassKg", measurement.getFatMassKg(), request.fatMassKg())
			.compare("musclePct", measurement.getMusclePct(), request.musclePct())
			.compare("muscleMassKg", measurement.getMuscleMassKg(), request.muscleMassKg())
			.compare("waistCm", measurement.getWaistCm(), request.waistCm())
			.compare("hipsCm", measurement.getHipsCm(), request.hipsCm())
			.compare("chestCm", measurement.getChestCm(), request.chestCm())
			.compare("armCm", measurement.getArmCm(), request.armCm())
			.compare("thighCm", measurement.getThighCm(), request.thighCm())
			.compare("notes", measurement.getNotes(), request.notes())
			.names();
		apply(measurement, request);
		ProgressMeasurement saved = measurements.saveAndFlush(measurement);
		audit.record(current.id(),
				AuditEvent.updated(AuditEntityType.PROGRESS_MEASUREMENT, saved.getId(), clientId, changed));
		return respond(saved, current);
	}

	@Transactional
	public void delete(CurrentUser current, UUID clientId, UUID id) {
		policy.requireWriteAccess(current, clientId);
		ProgressMeasurement measurement = findOwned(current, clientId, id);
		measurements.delete(measurement);
		audit.record(current.id(),
				AuditEvent.deleted(AuditEntityType.PROGRESS_MEASUREMENT, measurement.getId(), clientId));
	}

	/** Unknown id or another client's measurement is 404; someone else's entry is 403. */
	private ProgressMeasurement findOwned(CurrentUser current, UUID clientId, UUID id) {
		ProgressMeasurement measurement = measurements.findByIdAndClientId(id, clientId)
			.orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "MEASUREMENT_NOT_FOUND"));
		if (!current.id().equals(measurement.getRecordedBy())) {
			throw new ApiException(HttpStatus.FORBIDDEN, "NOT_AUTHOR");
		}
		return measurement;
	}

	private void validate(UUID clientId, SaveMeasurementRequest request) {
		if (!request.hasValue()) {
			throw new FieldValidationException(List.of(new FieldViolation("values", "REQUIRED")));
		}
		if (request.measuredOn().isAfter(clientToday.of(clientId))) {
			throw new FieldValidationException(List.of(new FieldViolation("measuredOn", "IN_FUTURE")));
		}
	}

	private static void apply(ProgressMeasurement m, SaveMeasurementRequest request) {
		m.setMeasuredOn(request.measuredOn());
		m.setWeightKg(request.weightKg());
		m.setBodyFatPct(request.bodyFatPct());
		m.setFatMassKg(request.fatMassKg());
		m.setMusclePct(request.musclePct());
		m.setMuscleMassKg(request.muscleMassKg());
		m.setWaistCm(request.waistCm());
		m.setHipsCm(request.hipsCm());
		m.setChestCm(request.chestCm());
		m.setArmCm(request.armCm());
		m.setThighCm(request.thighCm());
		m.setNotes(request.notes());
	}

	/** Write access was already verified; the caller edits only their own entry. */
	private MeasurementResponse respond(ProgressMeasurement m, CurrentUser current) {
		AuthorResponse author = authors.byIds(Collections.singleton(m.getRecordedBy())).get(m.getRecordedBy());
		return MeasurementResponse.from(m, author, current.id(), true);
	}

}
