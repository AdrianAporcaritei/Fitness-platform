package com.anafitlab.backend.dashboard;

import static org.assertj.core.api.Assertions.assertThat;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import org.junit.jupiter.api.Test;

import com.anafitlab.backend.dashboard.dto.AttentionItemKind;
import com.anafitlab.backend.dashboard.dto.AttentionItemResponse;
import com.anafitlab.backend.dashboard.dto.AttentionReasonResponse;
import com.anafitlab.backend.dashboard.dto.AttentionReasonType;
import com.anafitlab.backend.dashboard.service.AttentionRules;
import com.anafitlab.backend.dashboard.service.ClientFacts;
import com.anafitlab.backend.dashboard.service.ClientFacts.TargetFrom;

class AttentionRulesTest {

	private static final LocalDate TODAY = LocalDate.of(2026, 12, 9);

	private static LocalDate d(int month, int day) {
		return LocalDate.of(2026, month, day);
	}

	/** Planned far enough ahead that NOTHING_SCHEDULED does not interfere. */
	private static final LocalDate AHEAD = d(12, 12);

	private static ClientFacts facts(List<LocalDate> planned, Map<LocalDate, BigDecimal> eaten,
			List<TargetFrom> targets) {
		return new ClientFacts(TODAY, planned, eaten, targets);
	}

	private static Map<LocalDate, BigDecimal> eaten(Object... pairs) {
		Map<LocalDate, BigDecimal> map = new LinkedHashMap<>();
		for (int i = 0; i < pairs.length; i += 2) {
			map.put((LocalDate) pairs[i], new BigDecimal((String) pairs[i + 1]));
		}
		return map;
	}

	private static List<TargetFrom> target2000() {
		return List.of(new TargetFrom(d(11, 1), 2000));
	}

	private static AttentionReasonResponse find(List<AttentionReasonResponse> reasons, AttentionReasonType type) {
		return reasons.stream().filter(r -> r.type() == type).findFirst().orElse(null);
	}

	@Test
	void missedCountsPlannedInLast14Days() {
		var reasons = AttentionRules.reasons(facts(List.of(d(11, 25), d(12, 8), AHEAD), Map.of(), List.of()));
		var missed = find(reasons, AttentionReasonType.MISSED_WORKOUTS);
		assertThat(missed.count()).isEqualTo(2);
		assertThat(missed.since()).isEqualTo(d(11, 25));
		assertThat(missed.ofDays()).isNull();

		var none = AttentionRules.reasons(facts(List.of(d(11, 24), d(12, 9)), Map.of(), List.of()));
		assertThat(find(none, AttentionReasonType.MISSED_WORKOUTS)).isNull();
	}

	@Test
	void noFoodNeedsTargetAndThreeEmptyDays() {
		var reasons = AttentionRules.reasons(facts(List.of(AHEAD), eaten(d(12, 6), "2000.0"), target2000()));
		var noFood = find(reasons, AttentionReasonType.NO_FOOD_LOGGED);
		assertThat(noFood.count()).isEqualTo(3);
		assertThat(noFood.since()).isEqualTo(d(12, 6));

		var logged = AttentionRules.reasons(facts(List.of(AHEAD), eaten(d(12, 7), "2000.0"), target2000()));
		assertThat(find(logged, AttentionReasonType.NO_FOOD_LOGGED)).isNull();

		var noTarget = AttentionRules.reasons(facts(List.of(AHEAD), Map.of(), List.of()));
		assertThat(find(noTarget, AttentionReasonType.NO_FOOD_LOGGED)).isNull();

		var neverLogged = AttentionRules.reasons(facts(List.of(AHEAD), Map.of(), target2000()));
		assertThat(find(neverLogged, AttentionReasonType.NO_FOOD_LOGGED).since()).isNull();
	}

	@Test
	void offTargetNeedsThreeCountedDaysAndUnderHalf() {
		var three = AttentionRules.reasons(facts(List.of(AHEAD),
				eaten(d(12, 2), "2000.0", d(12, 4), "500.0", d(12, 8), "3000.0"), target2000()));
		var off = find(three, AttentionReasonType.OFF_TARGET);
		assertThat(off.count()).isEqualTo(1);
		assertThat(off.ofDays()).isEqualTo(3);
		assertThat(off.since()).isNull();

		var two = AttentionRules.reasons(
				facts(List.of(AHEAD), eaten(d(12, 7), "500.0", d(12, 8), "500.0"), target2000()));
		assertThat(find(two, AttentionReasonType.OFF_TARGET)).isNull();

		var half = AttentionRules.reasons(facts(List.of(AHEAD),
				eaten(d(12, 3), "2000.0", d(12, 4), "2000.0", d(12, 5), "500.0", d(12, 8), "500.0"), target2000()));
		assertThat(find(half, AttentionReasonType.OFF_TARGET)).isNull();

		// today is ignored: only 2 counted days remain
		var withToday = AttentionRules.reasons(facts(List.of(AHEAD),
				eaten(d(12, 7), "500.0", d(12, 8), "500.0", TODAY, "500.0"), target2000()));
		assertThat(find(withToday, AttentionReasonType.OFF_TARGET)).isNull();

		// a day before the target's validFrom is not counted
		var beforeTarget = AttentionRules.reasons(facts(List.of(AHEAD),
				eaten(d(12, 6), "500.0", d(12, 7), "500.0", d(12, 8), "500.0"),
				List.of(new TargetFrom(d(12, 7), 2000))));
		assertThat(find(beforeTarget, AttentionReasonType.OFF_TARGET)).isNull();
	}

	@Test
	void nothingScheduledLooksSevenDaysAhead() {
		assertThat(find(AttentionRules.reasons(facts(List.of(d(12, 15)), Map.of(), List.of())),
				AttentionReasonType.NOTHING_SCHEDULED)).isNull();
		var late = AttentionRules.reasons(facts(List.of(d(12, 16)), Map.of(), List.of()));
		assertThat(find(late, AttentionReasonType.NOTHING_SCHEDULED)).isNotNull();
		assertThat(find(AttentionRules.reasons(facts(List.of(TODAY), Map.of(), List.of())),
				AttentionReasonType.NOTHING_SCHEDULED)).isNull();
	}

	@Test
	void reasonsComeInTheDocumentedOrder() {
		var reasons = AttentionRules.reasons(facts(List.of(d(12, 1)), Map.of(), target2000()));
		assertThat(reasons).extracting(AttentionReasonResponse::type).containsExactly(
				AttentionReasonType.MISSED_WORKOUTS, AttentionReasonType.NO_FOOD_LOGGED,
				AttentionReasonType.NOTHING_SCHEDULED);
	}

	private static AttentionReasonResponse reason(AttentionReasonType type, LocalDate since) {
		return new AttentionReasonResponse(type, 1, null, since);
	}

	private static AttentionItemResponse client(String name, AttentionReasonResponse... reasons) {
		return new AttentionItemResponse(AttentionItemKind.CLIENT, UUID.randomUUID(), name, List.of(reasons));
	}

	private static AttentionItemResponse invitation(String name, LocalDate expiredOn) {
		return new AttentionItemResponse(AttentionItemKind.INVITATION, UUID.randomUUID(), name,
				List.of(AttentionRules.invitationExpired(expiredOn)));
	}

	@Test
	void sortOrdersByReasonCountThenOldestThenName() {
		var two = client("Zed", reason(AttentionReasonType.MISSED_WORKOUTS, d(12, 8)),
				reason(AttentionReasonType.OFF_TARGET, null));
		var older = client("Mia", reason(AttentionReasonType.MISSED_WORKOUTS, d(11, 30)));
		var newer = client("Ana", reason(AttentionReasonType.MISSED_WORKOUTS, d(12, 5)));
		var undated = client("Abe", reason(AttentionReasonType.NOTHING_SCHEDULED, null));
		var lower = client("anna", reason(AttentionReasonType.NOTHING_SCHEDULED, null));
		var upper = client("Bob", reason(AttentionReasonType.NOTHING_SCHEDULED, null));
		var invOld = invitation("old@x.ro", d(12, 1));
		var invNew = invitation("new@x.ro", d(12, 5));

		var input = List.of(invNew, upper, lower, newer, undated, invOld, older, two);
		var sorted = AttentionRules.sort(input);

		assertThat(sorted).containsExactly(two, older, newer, undated, lower, upper, invOld, invNew);
		assertThat(sorted).isNotSameAs(input);
	}
}
