package com.anafitlab.backend.review.service;

import com.anafitlab.backend.common.error.FieldValidationException;

/** The coach's message on a review: trimmed, at most 2000 characters (code points, like the DB's char_length). */
final class ReviewMessages {

	static final int MAX = 2000;

	private ReviewMessages() {
	}

	/** Blank (after trimming) is REQUIRED; over the limit TOO_LONG. */
	static String required(String raw) {
		String message = optional(raw);
		if (message == null) {
			throw FieldValidationException.of("message", "REQUIRED");
		}
		return message;
	}

	/** Null or blank (after trimming) is null; over the limit TOO_LONG. */
	static String optional(String raw) {
		if (raw == null) {
			return null;
		}
		String message = raw.strip();
		if (message.isEmpty()) {
			return null;
		}
		if (message.codePointCount(0, message.length()) > MAX) {
			throw FieldValidationException.of("message", "TOO_LONG");
		}
		return message;
	}

}
