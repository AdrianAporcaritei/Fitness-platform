package com.anafitlab.backend.auth.service;

import java.nio.ByteBuffer;
import java.nio.charset.StandardCharsets;
import java.security.GeneralSecurityException;
import java.security.SecureRandom;
import java.util.Base64;
import java.util.HexFormat;
import java.util.UUID;

import javax.crypto.Cipher;
import javax.crypto.Mac;
import javax.crypto.SecretKey;
import javax.crypto.spec.GCMParameterSpec;
import javax.crypto.spec.SecretKeySpec;

import org.springframework.stereotype.Component;

import com.anafitlab.backend.auth.config.TwoFactorProperties;

/**
 * Protects authenticator keys (AES-256-GCM, bound to the user) and backup codes (HMAC-SHA256) in the database, with
 * separate keys derived from {@code app.two-factor.key}, which must be at least 32 UTF-8 bytes.
 */
@Component
public class TwoFactorCrypto {

	private static final int MIN_KEY_BYTES = 32;

	private static final int NONCE_BYTES = 12;

	private static final int TAG_BITS = 128;

	private static final String CIPHER = "AES/GCM/NoPadding";

	private static final String HMAC = "HmacSHA256";

	private static final SecureRandom RANDOM = new SecureRandom();

	private final SecretKey secretKey;

	private final SecretKey backupCodeKey;

	public TwoFactorCrypto(TwoFactorProperties properties) {
		SecretKey configured = configuredKey(properties);
		this.secretKey = new SecretKeySpec(hmac(configured, "totp-secret-v1"), "AES");
		this.backupCodeKey = new SecretKeySpec(hmac(configured, "backup-code-v1"), HMAC);
	}

	/** Base64 of the nonce, the encrypted secret and the tag. */
	public String encrypt(byte[] secret, UUID userId) {
		byte[] nonce = new byte[NONCE_BYTES];
		RANDOM.nextBytes(nonce);
		try {
			byte[] encrypted = cipher(Cipher.ENCRYPT_MODE, nonce, userId).doFinal(secret);
			return Base64.getEncoder().encodeToString(
					ByteBuffer.allocate(NONCE_BYTES + encrypted.length).put(nonce).put(encrypted).array());
		}
		catch (GeneralSecurityException e) {
			throw new IllegalStateException(e);
		}
	}

	/** Throws {@link IllegalStateException} if the value was changed or belongs to another user or server key. */
	public byte[] decrypt(String stored, UUID userId) {
		try {
			ByteBuffer buffer = ByteBuffer.wrap(Base64.getDecoder().decode(stored));
			if (buffer.remaining() < NONCE_BYTES) {
				throw new IllegalStateException("The stored two-factor secret is too short");
			}
			byte[] nonce = new byte[NONCE_BYTES];
			buffer.get(nonce);
			byte[] encrypted = new byte[buffer.remaining()];
			buffer.get(encrypted);
			return cipher(Cipher.DECRYPT_MODE, nonce, userId).doFinal(encrypted);
		}
		catch (GeneralSecurityException | IllegalArgumentException e) {
			throw new IllegalStateException(
					"The stored two-factor secret cannot be decrypted; was app.two-factor.key changed?", e);
		}
	}

	/** 64 lowercase hex characters; the same code always gives the same hash. */
	public String hashBackupCode(String normalized) {
		return HexFormat.of().formatHex(hmac(backupCodeKey, normalized));
	}

	private Cipher cipher(int mode, byte[] nonce, UUID userId) throws GeneralSecurityException {
		Cipher cipher = Cipher.getInstance(CIPHER);
		cipher.init(mode, secretKey, new GCMParameterSpec(TAG_BITS, nonce));
		cipher.updateAAD(userId.toString().getBytes(StandardCharsets.UTF_8));
		return cipher;
	}

	private static byte[] hmac(SecretKey key, String value) {
		try {
			Mac mac = Mac.getInstance(HMAC);
			mac.init(key);
			return mac.doFinal(value.getBytes(StandardCharsets.UTF_8));
		}
		catch (GeneralSecurityException e) {
			throw new IllegalStateException(e);
		}
	}

	private static SecretKey configuredKey(TwoFactorProperties properties) {
		String key = properties.key();
		if (key == null || key.isBlank()) {
			throw new IllegalStateException("app.two-factor.key is required");
		}
		byte[] bytes = key.getBytes(StandardCharsets.UTF_8);
		if (bytes.length < MIN_KEY_BYTES) {
			throw new IllegalStateException(
					"app.two-factor.key must be at least " + MIN_KEY_BYTES + " bytes (256 bits), got " + bytes.length);
		}
		return new SecretKeySpec(bytes, HMAC);
	}

}
