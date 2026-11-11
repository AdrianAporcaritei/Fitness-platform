package com.anafitlab.backend.common.audit;

import static org.assertj.core.api.Assertions.assertThat;

import java.math.BigDecimal;
import java.time.LocalDate;

import org.junit.jupiter.api.Test;

import com.anafitlab.backend.client.entity.RelationshipStatus;

class ChangedFieldsTest {

	@Test
	void noChangesGivesEmptyList() {
		assertThat(ChangedFields.start().names()).isEmpty();
		assertThat(ChangedFields.start().compare("a", 1, 1).names()).isEmpty();
	}

	@Test
	void differentValuesAreListedInOrder() {
		assertThat(ChangedFields.start().compare("a", 1, 2).compare("b", "x", "x").compare("c", null, "y").names())
			.containsExactly("a", "c");
	}

	@Test
	void nullsOnEitherSide() {
		assertThat(ChangedFields.start().compare("a", null, null).names()).isEmpty();
		assertThat(ChangedFields.start().compare("a", null, "v").names()).containsExactly("a");
		assertThat(ChangedFields.start().compare("a", "v", null).names()).containsExactly("a");
	}

	@Test
	void bigDecimalComparesByValue() {
		assertThat(ChangedFields.start().compare("w", new BigDecimal("72.4"), new BigDecimal("72.40")).names())
			.isEmpty();
		assertThat(ChangedFields.start().compare("w", new BigDecimal("72.4"), new BigDecimal("72.5")).names())
			.containsExactly("w");
	}

	@Test
	void enumsAndDatesUseEquals() {
		assertThat(ChangedFields.start()
			.compare("s", RelationshipStatus.ACTIVE, RelationshipStatus.ACTIVE)
			.compare("t", RelationshipStatus.ACTIVE, RelationshipStatus.PAUSED)
			.compare("d", LocalDate.of(2026, 1, 1), LocalDate.of(2026, 1, 1))
			.compare("e", LocalDate.of(2026, 1, 1), LocalDate.of(2026, 1, 2))
			.names()).containsExactly("t", "e");
	}

}
