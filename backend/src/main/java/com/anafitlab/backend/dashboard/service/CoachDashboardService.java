package com.anafitlab.backend.dashboard.service;

import java.math.BigDecimal;
import java.time.Clock;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.time.temporal.TemporalAdjusters;
import java.util.ArrayList;
import java.util.Collections;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.client.entity.CoachInvite;
import com.anafitlab.backend.client.entity.InviteStatus;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.client.repository.CoachInviteRepository;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.dashboard.dto.AttentionItemKind;
import com.anafitlab.backend.dashboard.dto.AttentionItemResponse;
import com.anafitlab.backend.dashboard.dto.AttentionReasonResponse;
import com.anafitlab.backend.dashboard.dto.CoachDashboardResponse;
import com.anafitlab.backend.dashboard.dto.DashboardClientsResponse;
import com.anafitlab.backend.dashboard.dto.DashboardFoodTodayResponse;
import com.anafitlab.backend.dashboard.dto.DashboardWeekResponse;
import com.anafitlab.backend.dashboard.dto.TodayWorkoutResponse;
import com.anafitlab.backend.dashboard.repository.DashboardClientQuery;
import com.anafitlab.backend.dashboard.repository.DashboardClientQuery.DashboardClient;
import com.anafitlab.backend.dashboard.service.ClientFacts.TargetFrom;
import com.anafitlab.backend.nutrition.entity.NutritionTarget;
import com.anafitlab.backend.nutrition.repository.LoggedDaysQuery;
import com.anafitlab.backend.nutrition.repository.NutritionTargetRepository;
import com.anafitlab.backend.profile.service.ClientToday;
import com.anafitlab.backend.workout.entity.WorkoutStatus;
import com.anafitlab.backend.workout.repository.ClientWorkoutQuery;
import com.anafitlab.backend.workout.repository.ClientWorkoutRow;

/**
 * The coach home: reads the coach's clients, workouts, food and targets in a fixed number of queries, then applies
 * {@link AttentionRules} per client. Every date is the client's own.
 */
@Service
public class CoachDashboardService {

	private final DashboardClientQuery clientQuery;

	private final ClientWorkoutQuery workouts;

	private final LoggedDaysQuery loggedDays;

	private final NutritionTargetRepository targets;

	private final CoachInviteRepository invites;

	private final ClientToday clientToday;

	private final Clock clock;

	CoachDashboardService(DashboardClientQuery clientQuery, ClientWorkoutQuery workouts, LoggedDaysQuery loggedDays,
			NutritionTargetRepository targets, CoachInviteRepository invites, ClientToday clientToday, Clock clock) {
		this.clientQuery = clientQuery;
		this.workouts = workouts;
		this.loggedDays = loggedDays;
		this.targets = targets;
		this.invites = invites;
		this.clientToday = clientToday;
		this.clock = clock;
	}

	@Transactional(readOnly = true)
	public CoachDashboardResponse dashboard(CurrentUser caller) {
		UUID coachId = caller.id();
		List<DashboardClient> all = clientQuery.clients(coachId);
		List<DashboardClient> active = all.stream().filter(c -> c.status() == RelationshipStatus.ACTIVE).toList();
		int paused = all.size() - active.size();
		int invited = (int) invites.countByCoachIdAndStatus(coachId, InviteStatus.PENDING);

		List<AttentionItemResponse> items = new ArrayList<>();
		List<TodayWorkoutResponse> today = new ArrayList<>();
		int completed = 0;
		int scheduled = 0;
		int foodLogged = 0;
		int withTarget = 0;

		if (!active.isEmpty()) {
			List<UUID> ids = active.stream().map(DashboardClient::id).toList();
			Map<UUID, LocalDate> todays = new HashMap<>();
			for (DashboardClient c : active) {
				todays.put(c.id(), clientToday.ofZone(c.timezone()));
			}
			LocalDate from = Collections.min(todays.values()).minusDays(AttentionRules.MISSED_DAYS);
			LocalDate to = Collections.max(todays.values()).plusDays(AttentionRules.AHEAD_DAYS - 1L);

			Map<UUID, List<ClientWorkoutRow>> workoutsByClient = new HashMap<>();
			for (ClientWorkoutRow row : workouts.ofClients(ids, coachId, from, to, todays)) {
				workoutsByClient.computeIfAbsent(row.clientId(), k -> new ArrayList<>()).add(row);
			}
			Map<UUID, Map<LocalDate, BigDecimal>> eaten = loggedDays.eatenKcal(ids, from, to);
			Map<UUID, List<TargetFrom>> targetsByClient = new HashMap<>();
			for (NutritionTarget t : targets.findByClientIdInOrderByValidFromDesc(ids)) {
				targetsByClient.computeIfAbsent(t.getClientId(), k -> new ArrayList<>())
					.add(new TargetFrom(t.getValidFrom(), t.getKcal()));
			}

			List<TodayEntry> todayEntries = new ArrayList<>();
			for (DashboardClient c : active) {
				LocalDate day = todays.get(c.id());
				LocalDate monday = day.with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
				LocalDate sunday = monday.plusDays(6);
				List<LocalDate> planned = new ArrayList<>();
				for (ClientWorkoutRow row : workoutsByClient.getOrDefault(c.id(), List.of())) {
					LocalDate date = row.workout().scheduledDate();
					if (row.workout().status() == WorkoutStatus.PLANNED) {
						planned.add(date);
					}
					if (!date.isBefore(monday) && !date.isAfter(sunday)) {
						scheduled++;
						if (row.workout().status() == WorkoutStatus.COMPLETED) {
							completed++;
						}
					}
					if (date.equals(day)) {
						todayEntries.add(new TodayEntry(c.name(), new TodayWorkoutResponse(c.id(), c.name(),
								c.avatar(), row.workout())));
					}
				}
				// The window is shared by all clients; keep only this client's own [today - 14, today].
				LocalDate earliest = day.minusDays(AttentionRules.MISSED_DAYS);
				Map<LocalDate, BigDecimal> ownEaten = new HashMap<>();
				eaten.getOrDefault(c.id(), Map.of()).forEach((date, kcal) -> {
					if (!date.isBefore(earliest) && !date.isAfter(day)) {
						ownEaten.put(date, kcal);
					}
				});
				ClientFacts facts = new ClientFacts(day, planned, ownEaten,
						targetsByClient.getOrDefault(c.id(), List.of()));
				if (facts.targetOn(day) != null) {
					withTarget++;
					if (facts.eatenByDay().containsKey(day)) {
						foodLogged++;
					}
				}
				List<AttentionReasonResponse> reasons = AttentionRules.reasons(facts);
				if (!reasons.isEmpty()) {
					items.add(new AttentionItemResponse(AttentionItemKind.CLIENT, c.id(), c.name(), c.avatar(),
							reasons));
				}
			}
			todayEntries.sort(Comparator
				.comparing((TodayEntry e) -> e.response().workout().startTime(),
						Comparator.nullsLast(Comparator.<String>naturalOrder()))
				.thenComparing(TodayEntry::name, String.CASE_INSENSITIVE_ORDER));
			todayEntries.forEach(e -> today.add(e.response()));
		}

		for (CoachInvite invite : invites.findByCoachIdAndStatusAndExpiresAtBefore(coachId, InviteStatus.PENDING,
				clock.instant())) {
			String name = invite.getLabel() != null && !invite.getLabel().isBlank() ? invite.getLabel()
					: (invite.getEmail() == null ? "" : invite.getEmail());
			LocalDate expiredOn = invite.getExpiresAt().atZone(ZoneOffset.UTC).toLocalDate();
			items.add(new AttentionItemResponse(AttentionItemKind.INVITATION, invite.getId(), name,
					List.of(AttentionRules.invitationExpired(expiredOn))));
		}

		return new CoachDashboardResponse(new DashboardClientsResponse(active.size(), paused, invited),
				new DashboardWeekResponse(completed, scheduled), new DashboardFoodTodayResponse(foodLogged, withTarget),
				today, AttentionRules.sort(items));
	}

	private record TodayEntry(String name, TodayWorkoutResponse response) {
	}

}
