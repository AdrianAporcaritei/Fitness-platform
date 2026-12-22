package com.anafitlab.backend.common.validation;

import com.anafitlab.backend.common.error.FieldValidationException;

/** Free text (review messages, chat bodies): trimmed, at most 2000 characters (code points, like the DB's char_length). */
public final class TrimmedText {

	public static final int MAX = 2000;

	private TrimmedText() {
	}

	/** Blank (after trimming) is REQUIRED on {@code field}; over the limit TOO_LONG. */
	public static String required(String raw, String field) {
		String text = optional(raw, field);
		if (text == null) {
			throw FieldValidationException.of(field, "REQUIRED");
		}
		return text;
	}

	/** Null or blank (after trimming) is null; over the limit TOO_LONG on {@code field}. */
	public static String optional(String raw, String field) {
		if (raw == null) {
			return null;
		}
		String text = raw.strip();
		if (text.isEmpty()) {
			return null;
		}
		if (text.codePointCount(0, text.length()) > MAX) {
			throw FieldValidationException.of(field, "TOO_LONG");
		}
		return text;
	}

}
