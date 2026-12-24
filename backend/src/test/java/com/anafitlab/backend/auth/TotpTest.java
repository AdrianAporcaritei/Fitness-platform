package com.anafitlab.backend.auth;

import static org.assertj.core.api.Assertions.assertThat;

import java.nio.charset.StandardCharsets;
import java.time.Instant;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.junit.jupiter.params.provider.NullSource;
import org.junit.jupiter.params.provider.ValueSource;

import com.anafitlab.backend.auth.util.Totp;

class TotpTest {

	/** The SHA-1 key of RFC 6238, appendix B. */
	private static final byte[] SECRET = "12345678901234567890".getBytes(StandardCharsets.US_ASCII);

	/** Its code is 081804 (RFC 6238). */
	private static final Instant NOW = Instant.ofEpochSecond(1111111109);

	@ParameterizedTest
	@CsvSource({"59,287082", "1111111109,081804", "1111111111,050471", "1234567890,005924", "2000000000,279037"})
	void rfcVectors(long epochSecond, String code) {
		assertThat(Totp.code(SECRET, Totp.step(Instant.ofEpochSecond(epochSecond)))).isEqualTo(code);
	}

	@Test
	void aStepLastsThirtySeconds() {
		assertThat(Totp.step(Instant.ofEpochSecond(59))).isEqualTo(1);
		assertThat(Totp.step(Instant.ofEpochSecond(60))).isEqualTo(2);
	}

	@Test
	void acceptsThePreviousAndNextPeriodOnly() {
		long current = Totp.step(NOW);
		for (long step = current - 1; step <= current + 1; step++) {
			assertThat(Totp.matchingStep(SECRET, Totp.code(SECRET, step), NOW)).hasValue(step);
		}
		assertThat(Totp.matchingStep(SECRET, Totp.code(SECRET, current - 2), NOW)).isEmpty();
		assertThat(Totp.matchingStep(SECRET, Totp.code(SECRET, current + 2), NOW)).isEmpty();
	}

	@Test
	void ignoresSpaces() {
		assertThat(Totp.matchingStep(SECRET, " 287 082 ", Instant.ofEpochSecond(59))).hasValue(1);
	}

	@ParameterizedTest
	@NullSource
	@ValueSource(strings = {"", "81804", "0818040", "08180a", "٠٨١٨٠٤"})
	void rejectsAnythingButSixDigits(String code) {
		assertThat(Totp.matchingStep(SECRET, code, NOW)).isEmpty();
	}

	@Test
	void newSecretsAreTwentyRandomBytes() {
		assertThat(Totp.newSecret()).hasSize(20).isNotEqualTo(Totp.newSecret());
	}

	@Test
	void uriNamesTheAppAndTheAccount() {
		assertThat(Totp.uri(SECRET, "a+b@x.test")).isEqualTo("otpauth://totp/Ana%20Fit%20Lab:a%2Bb%40x.test"
				+ "?secret=GEZDGNBVGY3TQOJQGEZDGNBVGY3TQOJQ&issuer=Ana%20Fit%20Lab");
	}

}
