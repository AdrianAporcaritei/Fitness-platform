package com.anafitlab.backend.nutrition;

import static org.assertj.core.api.Assertions.assertThat;

import java.math.BigDecimal;

import org.junit.jupiter.api.Test;

import com.anafitlab.backend.nutrition.service.OnTarget;

class OnTargetTest {

	@Test
	void tenPercentEitherSideIsOnTarget() {
		assertThat(OnTarget.within(new BigDecimal("1800.0"), 2000)).isTrue();
		assertThat(OnTarget.within(new BigDecimal("2200.0"), 2000)).isTrue();
		assertThat(OnTarget.within(new BigDecimal("2000.0"), 2000)).isTrue();
	}

	@Test
	void justOutsideTenPercentIsOffTarget() {
		assertThat(OnTarget.within(new BigDecimal("1799.9"), 2000)).isFalse();
		assertThat(OnTarget.within(new BigDecimal("2200.1"), 2000)).isFalse();
	}

	@Test
	void smallTargetUsesTheSameRule() {
		assertThat(OnTarget.within(new BigDecimal("900.0"), 1000)).isTrue();
	}
}
