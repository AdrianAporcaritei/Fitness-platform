package com.anafitlab.backend.dashboard.service;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.UUID;

import com.anafitlab.backend.dashboard.dto.AttentionItemKind;
import com.anafitlab.backend.dashboard.dto.AttentionItemResponse;
import com.anafitlab.backend.dashboard.dto.AttentionReasonResponse;
import com.anafitlab.backend.dashboard.dto.AttentionReasonType;
import com.anafitlab.backend.nutrition.service.OnTarget;
import com.anafitlab.backend.workout.service.ClientWorkoutService;

/** Which clients need the coach's attention and why. Pure rules: no Spring, no database. */
public final class AttentionRules {

	public static final int MISSED_DAYS = ClientWorkoutService.MISSED_DAYS;
	public static final int NO_FOOD_DAYS = 3;
	public static final int OFF_TARGET_DAYS = 7;
	public static final int OFF_TARGET_MIN_DAYS = 3;
	public static final int AHEAD_DAYS = 7;

	private AttentionRules() {
	}

	/** The reasons for one client, in the order MISSED_WORKOUTS, NO_FOOD_LOGGED, OFF_TARGET, NOTHING_SCHEDULED. */
	public static List<AttentionReasonResponse> reasons(ClientFacts facts) {
		List<AttentionReasonResponse> reasons = new ArrayList<>();
		LocalDate today = facts.today();

		List<LocalDate> missed = facts.plannedDates().stream()
				.filter(d -> !d.isBefore(today.minusDays(MISSED_DAYS)) && d.isBefore(today)).sorted().toList();
		if (!missed.isEmpty()) {
			reasons.add(new AttentionReasonResponse(AttentionReasonType.MISSED_WORKOUTS, missed.size(), null,
					missed.get(0)));
		}

		if (facts.targetOn(today) != null && noFoodRecently(facts)) {
			LocalDate cutoff = today.minusDays(NO_FOOD_DAYS - 1L);
			LocalDate since = facts.eatenByDay().keySet().stream().filter(d -> d.isBefore(cutoff))
					.max(Comparator.naturalOrder()).orElse(null);
			reasons.add(new AttentionReasonResponse(AttentionReasonType.NO_FOOD_LOGGED, NO_FOOD_DAYS, null, since));
		}

		int counted = 0;
		int onTarget = 0;
		for (Map.Entry<LocalDate, BigDecimal> day : facts.eatenByDay().entrySet()) {
			LocalDate date = day.getKey();
			if (date.isBefore(today.minusDays(OFF_TARGET_DAYS)) || !date.isBefore(today)) {
				continue;
			}
			Integer target = facts.targetOn(date);
			if (target == null) {
				continue;
			}
			counted++;
			if (OnTarget.within(day.getValue(), target)) {
				onTarget++;
			}
		}
		if (counted >= OFF_TARGET_MIN_DAYS && onTarget * 2 < counted) {
			reasons.add(new AttentionReasonResponse(AttentionReasonType.OFF_TARGET, onTarget, counted, null));
		}

		boolean scheduled = facts.plannedDates().stream()
				.anyMatch(d -> !d.isBefore(today) && d.isBefore(today.plusDays(AHEAD_DAYS)));
		if (!scheduled) {
			reasons.add(new AttentionReasonResponse(AttentionReasonType.NOTHING_SCHEDULED, null, null, null));
		}
		return reasons;
	}

	public static AttentionReasonResponse invitationExpired(LocalDate expiredOn) {
		return new AttentionReasonResponse(AttentionReasonType.INVITATION_EXPIRED, null, null, expiredOn);
	}

	/**
	 * Clients first (more reasons, then the oldest problem, then name, then id), invitations after them
	 * (oldest expiry, then name). Returns a new list.
	 */
	public static List<AttentionItemResponse> sort(List<AttentionItemResponse> items) {
		Comparator<AttentionItemResponse> byName = Comparator.comparing(AttentionItemResponse::name,
				String.CASE_INSENSITIVE_ORDER);
		Comparator<LocalDate> datedFirst = Comparator.nullsLast(Comparator.<LocalDate>naturalOrder());
		Comparator<AttentionItemResponse> byOldest = Comparator.comparing(AttentionRules::oldestSince, datedFirst);
		Comparator<AttentionItemResponse> byId = Comparator.comparing(AttentionItemResponse::id,
				Comparator.nullsLast(Comparator.<UUID>naturalOrder()));
		Comparator<AttentionItemResponse> order = Comparator
				.comparing((AttentionItemResponse i) -> i.kind() == AttentionItemKind.CLIENT ? 0 : 1)
				.thenComparing(i -> i.kind() == AttentionItemKind.CLIENT ? -i.reasons().size() : 0)
				.thenComparing(byOldest).thenComparing(byName).thenComparing(byId);
		return items.stream().sorted(order).toList();
	}

	private static LocalDate oldestSince(AttentionItemResponse item) {
		return item.reasons().stream().map(AttentionReasonResponse::since).filter(Objects::nonNull)
				.min(Comparator.naturalOrder()).orElse(null);
	}

	private static boolean noFoodRecently(ClientFacts facts) {
		for (int i = 0; i < NO_FOOD_DAYS; i++) {
			if (facts.eatenByDay().containsKey(facts.today().minusDays(i))) {
				return false;
			}
		}
		return true;
	}
}
