package com.anafitlab.backend.task.repository;

import jakarta.persistence.LockModeType;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import com.anafitlab.backend.task.entity.Task;
import com.anafitlab.backend.task.entity.TaskStatus;

public interface TaskRepository extends JpaRepository<Task, UUID> {

	/** Open tasks: earliest due day first, then those without one; newest first within the same day. */
	@Query("SELECT t FROM Task t WHERE t.clientId = :clientId AND t.status = com.anafitlab.backend.task.entity.TaskStatus.OPEN ORDER BY t.dueDate ASC NULLS LAST, t.createdAt DESC, t.id")
	List<Task> findOpen(@Param("clientId") UUID clientId);

	/** Done and cancelled tasks, most recently closed first. */
	@Query("SELECT t FROM Task t WHERE t.clientId = :clientId AND t.status <> com.anafitlab.backend.task.entity.TaskStatus.OPEN ORDER BY coalesce(t.completedAt, t.updatedAt) DESC, t.id")
	Page<Task> findClosed(@Param("clientId") UUID clientId, Pageable pageable);

	long countByClientIdAndStatus(UUID clientId, TaskStatus status);

	/** Cancels every open task one coach gave one client. Bypasses the entity, so it sets updatedAt itself. */
	@Modifying
	@Query("UPDATE Task t SET t.status = com.anafitlab.backend.task.entity.TaskStatus.CANCELLED, t.updatedAt = :now WHERE t.coachId = :coachId AND t.clientId = :clientId AND t.status = com.anafitlab.backend.task.entity.TaskStatus.OPEN")
	void cancelOpen(@Param("coachId") UUID coachId, @Param("clientId") UUID clientId, @Param("now") Instant now);

	/** Locks the row, so two status changes cannot overwrite each other. */
	@Lock(LockModeType.PESSIMISTIC_WRITE)
	@Query("SELECT t FROM Task t WHERE t.id = :id AND t.clientId = :clientId")
	Optional<Task> findByIdAndClientIdForUpdate(@Param("id") UUID id, @Param("clientId") UUID clientId);

}
