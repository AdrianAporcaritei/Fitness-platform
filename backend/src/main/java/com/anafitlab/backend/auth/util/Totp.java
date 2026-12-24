package com.anafitlab.backend.auth.util;

import java.net.URLEncoder;
import java.nio.ByteBuffer;
import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.time.Instant;
import java.util.Locale;
import java.util.OptionalLong;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;

/** RFC 6238 codes with what every authenticator app supports: SHA-1, 6 digits, 30 seconds. */
public final class Totp {

	private static final String ISSUER = "Ana Fit Lab";

	private static final int SECRET_BYTES = 20;

	private static final int STEP_SECONDS = 30;

	private static final SecureRandom RANDOM = new SecureRandom();

	private Totp() {
	}

	public static byte[] newSecret() {
		byte[] secret = new byte[SECRET_BYTES];
		RANDOM.nextBytes(secret);
		return secret;
	}

	/** The 30-second period {@code now} falls in, counted from the epoch. */
	public static long step(Instant now) {
		return Math.floorDiv(now.getEpochSecond(), STEP_SECONDS);
	}

	public static String code(byte[] secret, long step) {
		byte[] hash = hmacSha1(secret, ByteBuffer.allocate(Long.BYTES).putLong(step).array());
		int offset = hash[hash.length - 1] & 0x0f;
		int number = ByteBuffer.wrap(hash).getInt(offset) & 0x7fffffff;
		return String.format(Locale.ROOT, "%06d", number % 1_000_000);
	}

	/**
	 * The period {@code code} belongs to: the current, previous or next one, for clocks that are slightly off.
	 * Empty when the code is wrong. Spaces are ignored.
	 */
	public static OptionalLong matchingStep(byte[] secret, String code, Instant now) {
		String digits = code == null ? "" : code.replaceAll("\\s", "");
		if (!digits.matches("[0-9]{6}")) {
			return OptionalLong.empty();
		}
		byte[] typed = digits.getBytes(StandardCharsets.US_ASCII);
		long current = step(now);
		OptionalLong match = OptionalLong.empty();
		for (long step = current - 1; step <= current + 1; step++) {
			if (MessageDigest.isEqual(typed, code(secret, step).getBytes(StandardCharsets.US_ASCII))) {
				match = OptionalLong.of(step);
			}
		}
		return match;
	}

	/** What the QR code holds. It contains the key: never log it. */
	public static String uri(byte[] secret, String email) {
		String issuer = encode(ISSUER);
		return "otpauth://totp/" + issuer + ":" + encode(email) + "?secret=" + Base32.encode(secret) + "&issuer="
				+ issuer;
	}

	/** Percent-encoding: some authenticator apps would show a form-encoded space as a plus. */
	private static String encode(String value) {
		return URLEncoder.encode(value, StandardCharsets.UTF_8).replace("+", "%20");
	}

	private static byte[] hmacSha1(byte[] key, byte[] data) {
		try {
			Mac mac = Mac.getInstance("HmacSHA1");
			mac.init(new SecretKeySpec(key, "HmacSHA1"));
			return mac.doFinal(data);
		}
		catch (GeneralSecurityException e) {
			throw new IllegalStateException(e);
		}
	}

}
