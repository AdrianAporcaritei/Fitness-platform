package com.anafitlab.backend.auth;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatIllegalStateException;

import java.util.Base64;
import java.util.UUID;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.NullSource;
import org.junit.jupiter.params.provider.ValueSource;

import com.anafitlab.backend.auth.config.TwoFactorProperties;
import com.anafitlab.backend.auth.service.TwoFactorCrypto;
import com.anafitlab.backend.auth.util.Totp;

class TwoFactorCryptoTest {

	private static final UUID USER = UUID.randomUUID();

	private final byte[] secret = Totp.newSecret();

	private final TwoFactorCrypto crypto = withKey("a".repeat(32));

	@Test
	void roundTrip() {
		assertThat(crypto.decrypt(crypto.encrypt(secret, USER), USER)).isEqualTo(secret);
	}

	@Test
	void encryptingTwiceDiffers() {
		assertThat(crypto.encrypt(secret, USER)).isNotEqualTo(crypto.encrypt(secret, USER));
	}

	@Test
	void anotherUserOrKeyOrAChangedByteCannotDecrypt() {
		String stored = crypto.encrypt(secret, USER);

		assertThatIllegalStateException().isThrownBy(() -> crypto.decrypt(stored, UUID.randomUUID()));
		assertThatIllegalStateException().isThrownBy(() -> withKey("b".repeat(32)).decrypt(stored, USER));
		int length = Base64.getDecoder().decode(stored).length;
		for (int i = 0; i < length; i++) {
			byte[] changed = Base64.getDecoder().decode(stored);
			changed[i] ^= 1;
			String tampered = Base64.getEncoder().encodeToString(changed);
			assertThatIllegalStateException().isThrownBy(() -> crypto.decrypt(tampered, USER));
		}
	}

	@ParameterizedTest
	@ValueSource(strings = {"", "AAAA", "not base64!"})
	void aMalformedValueCannotDecrypt(String stored) {
		assertThatIllegalStateException().isThrownBy(() -> crypto.decrypt(stored, USER));
	}

	@Test
	void backupHashDependsOnTheKey() {
		String hash = crypto.hashBackupCode("01112ABCDE");

		assertThat(hash).matches("[0-9a-f]{64}").isEqualTo(crypto.hashBackupCode("01112ABCDE"));
		assertThat(hash).isNotEqualTo(crypto.hashBackupCode("01112ABCDF"));
		assertThat(hash).isNotEqualTo(withKey("b".repeat(32)).hashBackupCode("01112ABCDE"));
	}

	@ParameterizedTest
	@NullSource
	@ValueSource(strings = {"", "                                        ", "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"})
	void refusesAMissingOrShortKey(String key) {
		assertThatIllegalStateException().isThrownBy(() -> withKey(key))
				.withMessageContaining("app.two-factor.key");
	}

	@Test
	void theKeyIsNotPrinted() {
		assertThat(new TwoFactorProperties("top-secret").toString()).doesNotContain("top-secret");
	}

	private static TwoFactorCrypto withKey(String key) {
		return new TwoFactorCrypto(new TwoFactorProperties(key));
	}

}
