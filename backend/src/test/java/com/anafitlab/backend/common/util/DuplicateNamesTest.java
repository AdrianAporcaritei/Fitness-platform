package com.anafitlab.backend.common.util;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;

class DuplicateNamesTest {

	@Test
	void appendsCopySuffix() {
		assertThat(DuplicateNames.copyOf("Squat")).isEqualTo("Squat (copy)");
	}

	@Test
	void trimsLongNamesTo120() {
		String copy = DuplicateNames.copyOf("a".repeat(120));
		assertThat(copy).isEqualTo("a".repeat(113) + " (copy)").hasSize(120);
	}

	@Test
	void keepsNamesThatFitExactly() {
		String copy = DuplicateNames.copyOf("a".repeat(113));
		assertThat(copy).isEqualTo("a".repeat(113) + " (copy)").hasSize(120);
	}

}
