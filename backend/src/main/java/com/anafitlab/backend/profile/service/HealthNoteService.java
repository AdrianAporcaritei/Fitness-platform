package com.anafitlab.backend.profile.service;

import java.time.Clock;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.client.service.ClientAccessPolicy;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.error.FieldValidationException;
import com.anafitlab.backend.common.error.FieldValidationException.FieldViolation;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.profile.dto.AuthorResponse;
import com.anafitlab.backend.profile.dto.HealthNoteResponse;
import com.anafitlab.backend.profile.dto.SaveHealthNoteRequest;
import com.anafitlab.backend.profile.entity.HealthNote;
import com.anafitlab.backend.profile.repository.HealthNoteRepository;

@Service
public class HealthNoteService {

	private static final int MAX_DESCRIPTION = 500;

	private final ClientAccessPolicy policy;
	private final HealthNoteRepository notes;
	private final AuthorLookup authors;
	private final Clock clock;

	HealthNoteService(ClientAccessPolicy policy, HealthNoteRepository notes, AuthorLookup authors, Clock clock) {
		this.policy = policy;
		this.notes = notes;
		this.authors = authors;
		this.clock = clock;
	}

	/** Active notes first, then inactive; each group newest {@code updatedAt} first. */
	@Transactional(readOnly = true)
	public List<HealthNoteResponse> list(CurrentUser current, UUID clientId) {
		policy.requireReadAccess(current, clientId);
		boolean canWrite = policy.canWrite(current, clientId);
		List<HealthNote> found = notes.findByClientId(clientId)
			.stream()
			.sorted(Comparator.comparing(HealthNote::isActive).reversed()
				.thenComparing(HealthNote::getUpdatedAt, Comparator.reverseOrder()))
			.toList();
		Map<UUID, AuthorResponse> byId = authors.byIds(found.stream().map(HealthNote::getCreatedBy).toList());
		return found.stream()
			.map(note -> HealthNoteResponse.from(note, byId.get(note.getCreatedBy()), current.id(), canWrite))
			.toList();
	}

	@Transactional
	public HealthNoteResponse create(CurrentUser current, UUID clientId, SaveHealthNoteRequest request) {
		policy.requireWriteAccess(current, clientId);
		validate(request);
		HealthNote note = new HealthNote();
		note.setClientId(clientId);
		note.setActive(true);
		note.setCreatedBy(current.id());
		apply(note, request);
		return respond(notes.saveAndFlush(note), current);
	}

	/** Full replacement of type, description and sinceDate; author only. */
	@Transactional
	public HealthNoteResponse update(CurrentUser current, UUID clientId, UUID id, SaveHealthNoteRequest request) {
		policy.requireWriteAccess(current, clientId);
		HealthNote note = find(clientId, id);
		if (!current.id().equals(note.getCreatedBy())) {
			throw new ApiException(HttpStatus.FORBIDDEN, "NOT_AUTHOR");
		}
		validate(request);
		apply(note, request);
		return respond(notes.saveAndFlush(note), current);
	}

	@Transactional
	public HealthNoteResponse setActive(CurrentUser current, UUID clientId, UUID id, boolean active) {
		policy.requireWriteAccess(current, clientId);
		HealthNote note = find(clientId, id);
		note.setActive(active);
		return respond(notes.saveAndFlush(note), current);
	}

	private HealthNote find(UUID clientId, UUID id) {
		return notes.findByIdAndClientId(id, clientId)
			.orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "HEALTH_NOTE_NOT_FOUND"));
	}

	private static void apply(HealthNote note, SaveHealthNoteRequest request) {
		note.setType(request.type());
		note.setDescription(request.description().trim());
		note.setSinceDate(request.sinceDate());
	}

	private void validate(SaveHealthNoteRequest request) {
		List<FieldViolation> errors = new ArrayList<>();
		if (request.description().trim().length() > MAX_DESCRIPTION) {
			errors.add(new FieldViolation("description", "TOO_LONG"));
		}
		LocalDate sinceDate = request.sinceDate();
		if (sinceDate != null && sinceDate.isAfter(LocalDate.now(clock.withZone(ZoneOffset.UTC)))) {
			errors.add(new FieldViolation("sinceDate", "IN_FUTURE"));
		}
		if (!errors.isEmpty()) {
			throw new FieldValidationException(errors);
		}
	}

	/** Write access was already verified, so the caller can change status; they edit only their own note. */
	private HealthNoteResponse respond(HealthNote note, CurrentUser current) {
		AuthorResponse author = authors.byIds(Collections.singleton(note.getCreatedBy()))
			.get(note.getCreatedBy());
		return HealthNoteResponse.from(note, author, current.id(), true);
	}

}
