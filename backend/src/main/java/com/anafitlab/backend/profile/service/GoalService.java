package com.anafitlab.backend.profile.service;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Clock;
import java.time.Instant;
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
import com.anafitlab.backend.common.audit.AuditEntityType;
import com.anafitlab.backend.common.audit.AuditEvent;
import com.anafitlab.backend.common.audit.AuditLog;
import com.anafitlab.backend.common.audit.ChangedFields;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.error.FieldValidationException;
import com.anafitlab.backend.common.error.FieldValidationException.FieldViolation;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.profile.dto.AuthorResponse;
import com.anafitlab.backend.profile.dto.GoalResponse;
import com.anafitlab.backend.profile.dto.SaveGoalRequest;
import com.anafitlab.backend.profile.entity.Goal;
import com.anafitlab.backend.profile.entity.GoalStatus;
import com.anafitlab.backend.profile.entity.GoalType;
import com.anafitlab.backend.profile.repository.GoalRepository;

@Service
public class GoalService {

	private static final int MAX_DESCRIPTION = 200;

	private static final int VALUE_SCALE = 2;

	private static final BigDecimal MAX_VALUE = new BigDecimal("99999.99");

	private final ClientAccessPolicy policy;
	private final GoalRepository goals;
	private final AuthorLookup authors;
	private final Clock clock;
	private final AuditLog audit;

	GoalService(ClientAccessPolicy policy, GoalRepository goals, AuthorLookup authors, Clock clock,
			AuditLog audit) {
		this.policy = policy;
		this.goals = goals;
		this.authors = authors;
		this.clock = clock;
		this.audit = audit;
	}

	/** ACTIVE goals first (newest {@code createdAt} first), then closed goals (newest {@code closedAt} first). */
	@Transactional(readOnly = true)
	public List<GoalResponse> list(CurrentUser current, UUID clientId) {
		policy.requireReadAccess(current, clientId);
		boolean canWrite = policy.canWrite(current, clientId);
		List<Goal> found = goals.findByClientId(clientId)
			.stream()
			.sorted(Comparator.comparing((Goal goal) -> goal.getStatus() != GoalStatus.ACTIVE)
				.thenComparing(GoalService::sortInstant, Comparator.reverseOrder()))
			.toList();
		Map<UUID, AuthorResponse> byId = authors.byIds(found.stream().map(Goal::getSetBy).toList());
		return found.stream()
			.map(goal -> GoalResponse.from(goal, byId.get(goal.getSetBy()), current.id(), canWrite))
			.toList();
	}

	private static Instant sortInstant(Goal goal) {
		return goal.getStatus() == GoalStatus.ACTIVE ? goal.getCreatedAt() : goal.getClosedAt();
	}

	@Transactional
	public GoalResponse create(CurrentUser current, UUID clientId, SaveGoalRequest request) {
		policy.requireWriteAccess(current, clientId);
		request = rounded(request);
		validate(request);
		Goal goal = new Goal();
		goal.setClientId(clientId);
		goal.setStatus(GoalStatus.ACTIVE);
		goal.setSetBy(current.id());
		apply(goal, request);
		Goal saved = goals.saveAndFlush(goal);
		audit.record(current.id(), AuditEvent.created(AuditEntityType.GOAL, saved.getId(), clientId));
		return respond(saved, current);
	}

	/** Full replacement of the create fields; author only, ACTIVE goals only. */
	@Transactional
	public GoalResponse update(CurrentUser current, UUID clientId, UUID id, SaveGoalRequest request) {
		policy.requireWriteAccess(current, clientId);
		Goal goal = findOpen(clientId, id);
		if (!current.id().equals(goal.getSetBy())) {
			throw new ApiException(HttpStatus.FORBIDDEN, "NOT_AUTHOR");
		}
		request = rounded(request);
		validate(request);
		List<String> changed = ChangedFields.start()
			.compare("type", goal.getType(), request.type())
			.compare("description", goal.getDescription(), normalized(request.description()))
			.compare("startValue", goal.getStartValue(), request.startValue())
			.compare("targetValue", goal.getTargetValue(), request.targetValue())
			.compare("unit", goal.getUnit(), request.unit())
			.compare("targetDate", goal.getTargetDate(), request.targetDate())
			.names();
		apply(goal, request);
		Goal saved = goals.saveAndFlush(goal);
		audit.record(current.id(), AuditEvent.updated(AuditEntityType.GOAL, saved.getId(), clientId, changed));
		return respond(saved, current);
	}

	@Transactional
	public GoalResponse close(CurrentUser current, UUID clientId, UUID id, GoalStatus status) {
		policy.requireWriteAccess(current, clientId);
		Goal goal = findOpen(clientId, id);
		if (status == GoalStatus.ACTIVE) {
			throw new FieldValidationException(List.of(new FieldViolation("status", "INVALID_STATUS_TRANSITION")));
		}
		goal.setStatus(status);
		goal.setClosedAt(Instant.now(clock));
		Goal saved = goals.saveAndFlush(goal);
		audit.record(current.id(),
				AuditEvent.updated(AuditEntityType.GOAL, saved.getId(), clientId, List.of("status")));
		return respond(saved, current);
	}

	/** Unknown id or another client's goal is 404; an already closed goal is 409. */
	private Goal findOpen(UUID clientId, UUID id) {
		Goal goal = goals.findByIdAndClientId(id, clientId)
			.orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "GOAL_NOT_FOUND"));
		if (goal.getStatus() != GoalStatus.ACTIVE) {
			throw new ApiException(HttpStatus.CONFLICT, "GOAL_CLOSED");
		}
		return goal;
	}

	/** Values at the stored scale, so validation, storage and the response all see the same number. */
	private static SaveGoalRequest rounded(SaveGoalRequest request) {
		return new SaveGoalRequest(request.type(), request.description(), scaled(request.startValue()),
				scaled(request.targetValue()), request.unit(), request.targetDate());
	}

	private static BigDecimal scaled(BigDecimal value) {
		return value == null ? null : value.setScale(VALUE_SCALE, RoundingMode.HALF_UP);
	}

	private static void apply(Goal goal, SaveGoalRequest request) {
		goal.setType(request.type());
		goal.setDescription(normalized(request.description()));
		goal.setStartValue(request.startValue());
		goal.setTargetValue(request.targetValue());
		goal.setUnit(request.unit());
		goal.setTargetDate(request.targetDate());
	}

	/** Trimmed text, or null when blank. */
	private static String normalized(String description) {
		if (description == null || description.isBlank()) {
			return null;
		}
		return description.trim();
	}

	private static void validate(SaveGoalRequest request) {
		List<FieldViolation> errors = new ArrayList<>();
		String description = normalized(request.description());
		if (description == null && request.type() == GoalType.CUSTOM) {
			errors.add(new FieldViolation("description", "DESCRIPTION_REQUIRED"));
		}
		else if (description != null && description.length() > MAX_DESCRIPTION) {
			errors.add(new FieldViolation("description", "TOO_LONG"));
		}
		if (outOfRange(request.startValue())) {
			errors.add(new FieldViolation("startValue", "OUT_OF_RANGE"));
		}
		if (outOfRange(request.targetValue())) {
			errors.add(new FieldViolation("targetValue", "OUT_OF_RANGE"));
		}
		boolean start = request.startValue() != null;
		boolean target = request.targetValue() != null;
		boolean unit = request.unit() != null;
		if (!(start == target && target == unit)) {
			errors.add(new FieldViolation("unit", "UNIT_INCOMPLETE"));
		}
		if (!errors.isEmpty()) {
			throw new FieldValidationException(errors);
		}
	}

	private static boolean outOfRange(BigDecimal value) {
		return value != null && (value.signum() <= 0 || value.compareTo(MAX_VALUE) > 0);
	}

	/** Write access was already verified, so the caller can change status; they edit only their own goal. */
	private GoalResponse respond(Goal goal, CurrentUser current) {
		AuthorResponse author = authors.byIds(Collections.singleton(goal.getSetBy())).get(goal.getSetBy());
		return GoalResponse.from(goal, author, current.id(), true);
	}

}
