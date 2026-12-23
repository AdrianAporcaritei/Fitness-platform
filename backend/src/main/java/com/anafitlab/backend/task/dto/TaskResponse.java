package com.anafitlab.backend.task.dto;

import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;

import com.anafitlab.backend.profile.dto.AuthorResponse;
import com.anafitlab.backend.task.entity.TaskStatus;

public record TaskResponse(UUID id, String title, String description, LocalDate dueDate, TaskStatus status,
		boolean overdue, Instant completedAt, Instant createdAt, AuthorResponse coach, boolean editable) {

}
