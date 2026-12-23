package com.anafitlab.backend.task.service;

import java.time.Clock;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.Set;
import java.util.UUID;

import org.springframework.context.event.EventListener;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.client.entity.CoachClient;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.client.repository.CoachClientRepository;
import com.anafitlab.backend.client.service.ClientAccessPolicy;
import com.anafitlab.backend.client.service.RelationshipEnded;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.error.FieldValidationException;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.common.validation.TrimmedText;
import com.anafitlab.backend.notification.dto.NotificationPayload;
import com.anafitlab.backend.notification.dto.NotificationType;
import com.anafitlab.backend.notification.service.NotificationService;
import com.anafitlab.backend.profile.dto.AuthorResponse;
import com.anafitlab.backend.profile.service.AuthorLookup;
import com.anafitlab.backend.profile.service.ClientToday;
import com.anafitlab.backend.task.dto.TaskPageResponse;
import com.anafitlab.backend.task.dto.TaskRequest;
import com.anafitlab.backend.task.dto.TaskResponse;
import com.anafitlab.backend.task.entity.Task;
import com.anafitlab.backend.task.entity.TaskStatus;
import com.anafitlab.backend.task.repository.TaskRepository;

/**
 * One-off to-dos a coach gives a client. Everyone with read access sees every task of the client; only the author,
 * as a coach with an ACTIVE relationship, edits or cancels it, and only while it is OPEN. The client only ticks and
 * undoes, while their relationship with the author is ACTIVE. Ending a relationship cancels that coach's open
 * tasks. Not audited.
 */
@Service
public class TaskService {

	private static final int MAX_TITLE = 200;

	private static final int MAX_OPEN = 50;

	private final ClientAccessPolicy policy;
	private final TaskRepository tasks;
	private final CoachClientRepository relationships;
	private final AuthorLookup authors;
	private final ClientToday clientToday;
	private final NotificationService notifications;
	private final Clock clock;

	TaskService(ClientAccessPolicy policy, TaskRepository tasks, CoachClientRepository relationships,
			AuthorLookup authors, ClientToday clientToday, NotificationService notifications, Clock clock) {
		this.policy = policy;
		this.tasks = tasks;
		this.relationships = relationships;
		this.authors = authors;
		this.clientToday = clientToday;
		this.notifications = notifications;
		this.clock = clock;
	}

	@Transactional(readOnly = true)
	public List<TaskResponse> listOpen(CurrentUser current, UUID clientId) {
		policy.requireReadAccess(current, clientId);
		return respondAll(current, clientId, tasks.findOpen(clientId));
	}

	@Transactional(readOnly = true)
	public TaskPageResponse listClosed(CurrentUser current, UUID clientId, int page, int size) {
		policy.requireReadAccess(current, clientId);
		Page<Task> found = tasks.findClosed(clientId, PageRequest.of(page, size));
		return new TaskPageResponse(respondAll(current, clientId, found.getContent()), page, size,
				found.getTotalElements(), found.getTotalPages());
	}

	@Transactional
	public TaskResponse create(CurrentUser current, UUID clientId, TaskRequest request) {
		requireCoach(current);
		// The lock serializes concurrent creates, so the open limit holds.
		relationships.findCurrentByCoachIdAndClientIdForUpdate(current.id(), clientId)
			.filter(link -> link.getStatus() == RelationshipStatus.ACTIVE)
			.orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "CLIENT_NOT_FOUND"));
		String title = title(request.title());
		String description = TrimmedText.optional(request.description(), "description");
		LocalDate today = clientToday.of(clientId);
		requireNotPast(request.dueDate(), today);
		if (tasks.countByClientIdAndStatus(clientId, TaskStatus.OPEN) >= MAX_OPEN) {
			throw new ApiException(HttpStatus.CONFLICT, "TOO_MANY_OPEN_TASKS");
		}
		Task task = new Task();
		task.setClientId(clientId);
		task.setCoachId(current.id());
		task.setStatus(TaskStatus.OPEN);
		task.setTitle(title);
		task.setDescription(description);
		task.setDueDate(request.dueDate());
		Task saved = tasks.saveAndFlush(task);
		notifications.notify(current.id(), clientId, NotificationType.TASK_ASSIGNED,
				NotificationPayload.taskAssigned(saved.getId(), saved.getTitle(), saved.getDueDate()));
		return respond(current, saved, today);
	}

	/** Replaces title, description and due day. A due day that is kept may be in the past. */
	@Transactional
	public TaskResponse update(CurrentUser current, UUID clientId, UUID id, TaskRequest request) {
		Task task = loadOwnOpen(current, clientId, id);
		String title = title(request.title());
		String description = TrimmedText.optional(request.description(), "description");
		LocalDate today = clientToday.of(clientId);
		if (!Objects.equals(request.dueDate(), task.getDueDate())) {
			requireNotPast(request.dueDate(), today);
		}
		task.setTitle(title);
		task.setDescription(description);
		task.setDueDate(request.dueDate());
		return respond(current, tasks.saveAndFlush(task), today);
	}

	@Transactional
	public TaskResponse cancel(CurrentUser current, UUID clientId, UUID id) {
		Task task = loadOwnOpen(current, clientId, id);
		task.setStatus(TaskStatus.CANCELLED);
		return respond(current, tasks.saveAndFlush(task), clientToday.of(clientId));
	}

	/** Ticks the task; ticking a DONE one changes nothing and notifies nobody. */
	@Transactional
	public TaskResponse complete(CurrentUser current, UUID clientId, UUID id) {
		Task task = loadTickable(current, clientId, id);
		LocalDate today = clientToday.of(clientId);
		if (task.getStatus() == TaskStatus.OPEN) {
			task.setStatus(TaskStatus.DONE);
			task.setCompletedAt(clock.instant());
			task = tasks.saveAndFlush(task);
			notifications.notifyGrouped(current.id(), task.getCoachId(), NotificationType.TASK_COMPLETED,
					NotificationPayload.taskCompleted(task.getId(), task.getTitle()),
					NotificationService.groupKey(NotificationType.TASK_COMPLETED, clientId, today));
		}
		return respond(current, task, today);
	}

	/** Undoes a tick; the open limit does not apply, it only guards new tasks. */
	@Transactional
	public TaskResponse reopen(CurrentUser current, UUID clientId, UUID id) {
		Task task = loadTickable(current, clientId, id);
		if (task.getStatus() == TaskStatus.DONE) {
			task.setStatus(TaskStatus.OPEN);
			task.setCompletedAt(null);
			task = tasks.saveAndFlush(task);
		}
		return respond(current, task, clientToday.of(clientId));
	}

	/**
	 * Nobody could close a former coach's open task, so it is cancelled with the relationship, in the same
	 * transaction (the caller holds the relationship lock). Notifies nobody.
	 */
	@EventListener
	void cancelOpenTasks(RelationshipEnded ended) {
		tasks.cancelOpen(ended.coachId(), ended.clientId(), clock.instant());
	}

	TaskResponse respond(CurrentUser caller, Task task, LocalDate clientToday) {
		AuthorResponse coach = authors.byIds(Set.of(task.getCoachId())).get(task.getCoachId());
		return toResponse(caller, task, clientToday, coach, actingCoachId(caller, task.getClientId()));
	}

	/** One query for the authors and one for the relationship, however many tasks there are. */
	private List<TaskResponse> respondAll(CurrentUser caller, UUID clientId, List<Task> found) {
		Map<UUID, AuthorResponse> coaches = authors.byIds(found.stream().map(Task::getCoachId).toList());
		UUID actingCoachId = actingCoachId(caller, clientId);
		LocalDate today = clientToday.of(clientId);
		return found.stream()
			.map(task -> toResponse(caller, task, today, coaches.get(task.getCoachId()), actingCoachId))
			.toList();
	}

	/**
	 * The coach whose tasks the caller may change: the caller as a coach with write access, or for the client the
	 * coach of their ACTIVE relationship. Null when the caller may change none.
	 */
	private UUID actingCoachId(CurrentUser caller, UUID clientId) {
		if (caller.role() == Role.COACH) {
			return policy.canWrite(caller, clientId) ? caller.id() : null;
		}
		return relationships.findCurrentByClientId(clientId)
			.filter(link -> link.getStatus() == RelationshipStatus.ACTIVE)
			.map(CoachClient::getCoachId)
			.orElse(null);
	}

	private static TaskResponse toResponse(CurrentUser caller, Task task, LocalDate today, AuthorResponse coach,
			UUID actingCoachId) {
		boolean open = task.getStatus() == TaskStatus.OPEN;
		boolean overdue = open && task.getDueDate() != null && task.getDueDate().isBefore(today);
		// The coach edits and cancels OPEN tasks; the client ticks and undoes anything not cancelled.
		boolean changeable = caller.role() == Role.COACH ? open : task.getStatus() != TaskStatus.CANCELLED;
		boolean editable = changeable && task.getCoachId().equals(actingCoachId);
		return new TaskResponse(task.getId(), task.getTitle(), task.getDescription(), task.getDueDate(),
				task.getStatus(), overdue, task.getCompletedAt(), task.getCreatedAt(), coach, editable);
	}

	private static void requireCoach(CurrentUser current) {
		if (current.role() != Role.COACH) {
			throw new ApiException(HttpStatus.NOT_FOUND, "CLIENT_NOT_FOUND");
		}
	}

	/** Missing, another client's or another coach's task: all 404. A closed one of the caller's: 409. */
	private Task loadOwnOpen(CurrentUser current, UUID clientId, UUID id) {
		requireCoach(current);
		policy.requireWriteAccess(current, clientId);
		Task task = tasks.findByIdAndClientIdForUpdate(id, clientId)
			.filter(found -> current.id().equals(found.getCoachId()))
			.orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "TASK_NOT_FOUND"));
		if (task.getStatus() != TaskStatus.OPEN) {
			throw new ApiException(HttpStatus.CONFLICT, "TASK_NOT_OPEN");
		}
		return task;
	}

	/**
	 * Locks the current relationship, then the task (the order workout actions use), so a concurrent pause or end
	 * cannot slip past. A coach, another client or no ACTIVE relationship with the author: 404. Cancelled: 409.
	 */
	private Task loadTickable(CurrentUser current, UUID clientId, UUID id) {
		if (current.role() != Role.CLIENT || !current.id().equals(clientId)) {
			throw new ApiException(HttpStatus.NOT_FOUND, "TASK_NOT_FOUND");
		}
		UUID activeCoachId = relationships.findCurrentByClientIdForUpdate(clientId)
			.filter(link -> link.getStatus() == RelationshipStatus.ACTIVE)
			.map(CoachClient::getCoachId)
			.orElse(null);
		Task task = tasks.findByIdAndClientIdForUpdate(id, clientId)
			.filter(found -> found.getCoachId().equals(activeCoachId))
			.orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "TASK_NOT_FOUND"));
		if (task.getStatus() == TaskStatus.CANCELLED) {
			throw new ApiException(HttpStatus.CONFLICT, "TASK_NOT_OPEN");
		}
		return task;
	}

	private static String title(String raw) {
		String title = TrimmedText.required(raw, "title");
		if (title.codePointCount(0, title.length()) > MAX_TITLE) {
			throw FieldValidationException.of("title", "TOO_LONG");
		}
		return title;
	}

	private static void requireNotPast(LocalDate dueDate, LocalDate today) {
		if (dueDate != null && dueDate.isBefore(today)) {
			throw FieldValidationException.of("dueDate", "DUE_DATE_IN_PAST");
		}
	}

}
