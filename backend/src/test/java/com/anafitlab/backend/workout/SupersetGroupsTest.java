package com.anafitlab.backend.workout;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.Arrays;
import java.util.List;

import org.junit.jupiter.api.Test;

import com.anafitlab.backend.workout.util.SupersetGroups;

class SupersetGroupsTest {

	@Test
	void normalizeRenumbersInOrderOfFirstAppearanceAndKeepsNulls() {
		assertThat(SupersetGroups.normalize(Arrays.asList(5, 5, null, 2, 2))).containsExactly(1, 1, null, 2, 2);
	}

	@Test
	void gapMakesEveryMemberInvalid() {
		assertThat(SupersetGroups.invalidIndexes(Arrays.asList(1, null, 1))).containsExactly(0, 2);
	}

	@Test
	void singleMemberIsInvalid() {
		assertThat(SupersetGroups.invalidIndexes(List.of(3))).containsExactly(0);
	}

	@Test
	void consecutiveRunsOfTwoAreValid() {
		assertThat(SupersetGroups.invalidIndexes(List.of(1, 1, 2, 2))).isEmpty();
	}

}
