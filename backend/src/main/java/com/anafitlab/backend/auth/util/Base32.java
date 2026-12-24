package com.anafitlab.backend.auth.util;

/** The text form of an authenticator key. */
public final class Base32 {

	private static final String ALPHABET = "ABCDEFGHIJKLMNOPQRSTUVWXYZ234567";

	private Base32() {
	}

	/** RFC 4648 Base32 without padding. */
	public static String encode(byte[] bytes) {
		StringBuilder sb = new StringBuilder((bytes.length * 8 + 4) / 5);
		int buffer = 0;
		int bits = 0;
		for (byte b : bytes) {
			buffer = buffer << 8 | b & 0xff;
			bits += 8;
			while (bits >= 5) {
				bits -= 5;
				sb.append(ALPHABET.charAt(buffer >> bits & 0x1f));
			}
			buffer &= (1 << bits) - 1;
		}
		if (bits > 0) {
			sb.append(ALPHABET.charAt(buffer << 5 - bits & 0x1f));
		}
		return sb.toString();
	}

}
