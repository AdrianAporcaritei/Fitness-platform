package com.anafitlab.backend.workout.util;

public final class DuplicateNames {

	private static final String SUFFIX = " (copy)";

	private static final int MAX_LENGTH = 120;

	private DuplicateNames() {
	}

	/** "{@code name} (copy)", with the original cut so the whole name is at most 120 characters. */
	public static String copyOf(String name) {
		String base = name.length() > MAX_LENGTH - SUFFIX.length() ? name.substring(0, MAX_LENGTH - SUFFIX.length()) : name;
		return base + SUFFIX;
	}

}
