package com.anafitlab.backend.common.util;

import java.util.Locale;

/** Builds SQL LIKE patterns from user input, so that {@code %}, {@code _} and {@code \} match literally. */
public final class LikePatterns {

	private LikePatterns() {
	}

	/** A case-folded "contains" pattern for {@code lower(column) LIKE :pattern ESCAPE '\'}. */
	public static String contains(String search) {
		String escaped = search.strip()
			.toLowerCase(Locale.ROOT)
			.replace("\\", "\\\\")
			.replace("%", "\\%")
			.replace("_", "\\_");
		return "%" + escaped + "%";
	}

}
