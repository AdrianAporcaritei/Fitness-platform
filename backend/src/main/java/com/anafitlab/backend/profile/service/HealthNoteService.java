package com.anafitlab.backend.profile.service;

import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionTemplate;

import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.client.service.ClientAccessPolicy;
import com.anafitlab.backend.common.audit.AuditAction;
import com.anafitlab.backend.common.audit.AuditEntityType;
import com.anafitlab.backend.common.audit.AuditEvent;
import com.anafitlab.backend.common.audit.AuditLog;
import com.anafitlab.backend.common.audit.ChangedFields;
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
	private final ClientToday today;
	private final AuditLog audit;
	private final TransactionTemplate readOnly;

	HealthNoteService(ClientAccessPolicy policy, HealthNoteRepository notes, AuthorLookup authors,
			ClientToday today, AuditLog audit, PlatformTransactionManager transactionManager) {
		this.policy = policy;
		this.notes = notes;
		this.authors = authors;
		this.today = today;
		this.audit = audit;
		this.readOnly = new TransactionTemplate(transactionManager);
		this.readOnly.setReadOnly(true);
	}

	/**
	 * Active notes first, then inactive; each group newest {@code updatedAt} first. Not transactional itself: the
	 * read runs in a read-only {@link TransactionTemplate} and the coach's access is audited after it has ended.
	 */
	public List<HealthNoteResponse> list(CurrentUser current, UUID clientId) {
		List<HealthNoteResponse> response = readOnly.execute(status -> read(current, clientId));
		if (current.role() == Role.COACH) {
			audit.recordIndependently(current.id(), AuditEvent.of(AuditAction.ACCESS_MEDICAL_INFO,
					AuditEntityType.MEDICAL_INFO, null, clientId, Map.of("count", response.size())));
		}
		return response;
	}

	private List<HealthNoteResponse> read(CurrentUser current, UUID clientId) {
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
		validate(clientId, request);
		HealthNote note = new HealthNote();
		note.setClientId(clientId);
		note.setActive(true);
		note.setCreatedBy(current.id());
		apply(note, request);
		HealthNote saved = notes.saveAndFlush(note);
		audit.record(current.id(), AuditEvent.created(AuditEntityType.MEDICAL_INFO, saved.getId(), clientId));
		return respond(saved, current);
	}

	/** Full replacement of type, description and sinceDate; author only. */
	@Transactional
	public HealthNoteResponse update(CurrentUser current, UUID clientId, UUID id, SaveHealthNoteRequest request) {
		policy.requireWriteAccess(current, clientId);
		HealthNote note = find(clientId, id);
		if (!current.id().equals(note.getCreatedBy())) {
			throw new ApiException(HttpStatus.FORBIDDEN, "NOT_AUTHOR");
		}
		validate(clientId, request);
		List<String> changed = ChangedFields.start()
			.compare("type", note.getType(), request.type())
			.compare("description", note.getDescription(), request.description().trim())
			.compare("sinceDate", note.getSinceDate(), request.sinceDate())
			.names();
		apply(note, request);
		HealthNote saved = notes.saveAndFlush(note);
		audit.record(current.id(), AuditEvent.updated(AuditEntityType.MEDICAL_INFO, saved.getId(), clientId, changed));
		return respond(saved, current);
	}

	@Transactional
	public HealthNoteResponse setActive(CurrentUser current, UUID clientId, UUID id, boolean active) {
		policy.requireWriteAccess(current, clientId);
		HealthNote note = find(clientId, id);
		List<String> changed = ChangedFields.start().compare("active", note.isActive(), active).names();
		note.setActive(active);
		HealthNote saved = notes.saveAndFlush(note);
		audit.record(current.id(), AuditEvent.updated(AuditEntityType.MEDICAL_INFO, saved.getId(), clientId, changed));
		return respond(saved, current);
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

	private void validate(UUID clientId, SaveHealthNoteRequest request) {
		List<FieldViolation> errors = new ArrayList<>();
		if (request.description().trim().length() > MAX_DESCRIPTION) {
			errors.add(new FieldViolation("description", "TOO_LONG"));
		}
		LocalDate sinceDate = request.sinceDate();
		if (sinceDate != null && sinceDate.isAfter(today.of(clientId))) {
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
