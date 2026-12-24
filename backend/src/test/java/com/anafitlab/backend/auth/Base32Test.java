package com.anafitlab.backend.auth;

import static org.assertj.core.api.Assertions.assertThat;

import java.nio.charset.StandardCharsets;

import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;

import com.anafitlab.backend.auth.util.Base32;

class Base32Test {

	/** RFC 4648, section 10, without the padding. */
	@ParameterizedTest
	@CsvSource({"'',''", "f,MY", "fo,MZXQ", "foo,MZXW6", "foob,MZXW6YQ", "fooba,MZXW6YTB", "foobar,MZXW6YTBOI"})
	void rfcVectors(String text, String encoded) {
		assertThat(Base32.encode(text.getBytes(StandardCharsets.US_ASCII))).isEqualTo(encoded);
	}

	@ParameterizedTest
	@CsvSource({"-1,74", "-128,QA"})
	void encodesBytesAboveSevenBits(byte value, String encoded) {
		assertThat(Base32.encode(new byte[] {value})).isEqualTo(encoded);
	}

}
