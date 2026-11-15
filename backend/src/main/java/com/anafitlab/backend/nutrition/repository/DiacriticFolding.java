package com.anafitlab.backend.nutrition.repository;

import java.util.Locale;

/** Case and Romanian-diacritic folding, kept identical in Java and in SQL so searches match both ways. */
public final class DiacriticFolding {

	/** Romanian diacritics and their plain letters, position by position (7 and 7). */
	private static final String FROM_CHARS = "ăâîșşțţ";

	private static final String TO_CHARS = "aaisstt";

	private DiacriticFolding() {
	}

	/** Lower-cases and strips the Romanian diacritics, matching {@link #sql} on a column. */
	public static String fold(String text) {
		StringBuilder folded = new StringBuilder();
		for (char c : text.toLowerCase(Locale.ROOT).toCharArray()) {
			int i = FROM_CHARS.indexOf(c);
			folded.append(i < 0 ? c : TO_CHARS.charAt(i));
		}
		return folded.toString();
	}

	/** The SQL expression that folds a column the same way. */
	public static String sql(String column) {
		return "translate(lower(" + column + "), '" + FROM_CHARS + "', '" + TO_CHARS + "')";
	}

}
