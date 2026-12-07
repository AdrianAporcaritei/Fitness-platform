package com.anafitlab.backend.nutrition.dto;

import jakarta.validation.constraints.Size;

/** The day's notes: trimmed, blank becomes null, at most 1000 characters after the trim. */
public record DiaryNotesRequest(@Size(max = 1000, message = "OUT_OF_RANGE") String notes) {

	public DiaryNotesRequest {
		notes = notes == null || notes.isBlank() ? null : notes.strip();
	}

}
