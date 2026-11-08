package com.anafitlab.backend.workout.dto;

/** Free-text notes from the client: trimmed, blank means none. */
final class Notes {

	private Notes() {
	}

	static String clean(String text) {
		if (text == null) {
			return null;
		}
		String stripped = text.strip();
		return stripped.isEmpty() ? null : stripped;
	}

}
