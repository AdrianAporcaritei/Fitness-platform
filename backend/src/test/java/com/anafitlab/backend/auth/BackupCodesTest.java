package com.anafitlab.backend.auth;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.List;

import org.junit.jupiter.api.Test;

import com.anafitlab.backend.auth.util.BackupCodes;

class BackupCodesTest {

	@Test
	void tenDistinctCodesInTheFormat() {
		List<String> codes = BackupCodes.generate();

		assertThat(codes).hasSize(10).doesNotHaveDuplicates()
				.allMatch(code -> code.matches("[0-9A-HJKMNP-TV-Z]{5}-[0-9A-HJKMNP-TV-Z]{5}"));
	}

	@Test
	void normalizesLooseTyping() {
		assertThat(BackupCodes.normalize(" o1il2-abcde ")).isEqualTo("01112ABCDE");
	}

	@Test
	void nothingTypedIsEmpty() {
		assertThat(BackupCodes.normalize(null)).isEmpty();
	}

}
