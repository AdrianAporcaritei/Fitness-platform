package com.anafitlab.backend.profile.dto;

import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;

import com.anafitlab.backend.profile.entity.HealthNote;
import com.anafitlab.backend.profile.entity.HealthNoteType;

public record HealthNoteResponse(UUID id, HealthNoteType type, String description, LocalDate sinceDate,
		boolean active, AuthorResponse createdBy, Instant createdAt, Instant updatedAt, boolean canEdit,
		boolean canChangeStatus) {

	/**
	 * @param author the note's author, or null when unknown (deleted account)
	 * @param callerId the caller's user id
	 * @param canWrite whether the caller has write access to the client's data
	 */
	public static HealthNoteResponse from(HealthNote note, AuthorResponse author, UUID callerId, boolean canWrite) {
		return new HealthNoteResponse(note.getId(), note.getType(), note.getDescription(), note.getSinceDate(),
				note.isActive(), author, note.getCreatedAt(), note.getUpdatedAt(),
				canWrite && callerId.equals(note.getCreatedBy()), canWrite);
	}

}
