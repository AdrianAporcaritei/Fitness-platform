package com.anafitlab.backend.auth.util;

import java.util.List;
import java.util.stream.Stream;

import com.anafitlab.backend.client.util.InviteCodes;

/** One-time codes for signing in without the authenticator app; same format and loose typing as invite codes. */
public final class BackupCodes {

	private static final int COUNT = 10;

	private BackupCodes() {
	}

	/** Ten new codes as shown to the user: {@code XXXXX-XXXXX}. */
	public static List<String> generate() {
		return Stream.generate(InviteCodes::generate).distinct().limit(COUNT).map(InviteCodes::display).toList();
	}

	/** Canonical form: uppercase, no spaces or dashes, O to 0, I and L to 1. */
	public static String normalize(String input) {
		return InviteCodes.normalize(input);
	}

}
