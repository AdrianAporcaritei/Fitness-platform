package com.anafitlab.backend.overview.service;

import java.math.BigDecimal;
import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.temporal.TemporalAdjusters;
import java.util.ArrayList;
import java.util.Collection;
import java.util.EnumMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Collectors;
import java.util.stream.Stream;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.client.entity.CoachClient;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.client.repository.CoachClientRepository;
import com.anafitlab.backend.client.service.ClientAccessPolicy;
import com.anafitlab.backend.common.error.FieldValidationException;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.nutrition.dto.DayTargetResponse;
import com.anafitlab.backend.nutrition.dto.DiaryDayResponse;
import com.anafitlab.backend.nutrition.dto.DiaryEntryResponse;
import com.anafitlab.backend.nutrition.dto.DiaryRangeResponse;
import com.anafitlab.backend.nutrition.dto.MealItemResponse;
import com.anafitlab.backend.nutrition.dto.MealResponse;
import com.anafitlab.backend.nutrition.entity.MealItemKind;
import com.anafitlab.backend.nutrition.entity.MealType;
import com.anafitlab.backend.nutrition.service.DiaryService;
import com.anafitlab.backend.nutrition.service.NutritionTargetService;
import com.anafitlab.backend.overview.dto.ClientOverviewResponse;
import com.anafitlab.backend.overview.dto.ExerciseLineResponse;
import com.anafitlab.backend.overview.dto.OverviewDayResponse;
import com.anafitlab.backend.overview.dto.OverviewExtrasResponse;
import com.anafitlab.backend.overview.dto.OverviewMealResponse;
import com.anafitlab.backend.overview.dto.OverviewNextWorkoutResponse;
import com.anafitlab.backend.overview.dto.OverviewWeekDayResponse;
import com.anafitlab.backend.overview.dto.OverviewWeekResponse;
import com.anafitlab.backend.overview.dto.OverviewWeightResponse;
import com.anafitlab.backend.overview.dto.OverviewWorkoutResponse;
import com.anafitlab.backend.profile.service.ClientToday;
import com.anafitlab.backend.profile.service.MeasurementService;
import com.anafitlab.backend.workout.dto.ClientWorkoutSummary;
import com.anafitlab.backend.workout.entity.WorkoutStatus;
import com.anafitlab.backend.workout.repository.ClientWorkoutQuery;
import com.anafitlab.backend.workout.repository.ExerciseLineQuery;
import com.anafitlab.backend.workout.service.ClientWorkoutService;
import com.anafitlab.backend.workout.service.ExerciseLine;

/** One day and its week at a glance, read from the diary, targets, workouts and weigh-ins (nothing is stored). */
@Service
public class ClientOverviewService {

	private static final int MAX_LINES = 3;

	private final ClientAccessPolicy access;

	private final ClientToday clientToday;

	private final CoachClientRepository links;

	private final DiaryService diary;

	private final NutritionTargetService targets;

	private final ClientWorkoutQuery workouts;

	private final ExerciseLineQuery exerciseLines;

	private final MeasurementService measurements;

	ClientOverviewService(ClientAccessPolicy access, ClientToday clientToday, CoachClientRepository links,
			DiaryService diary, NutritionTargetService targets, ClientWorkoutQuery workouts,
			ExerciseLineQuery exerciseLines, MeasurementService measurements) {
		this.access = access;
		this.clientToday = clientToday;
		this.links = links;
		this.diary = diary;
		this.targets = targets;
		this.workouts = workouts;
		this.exerciseLines = exerciseLines;
		this.measurements = measurements;
	}

	/** {@code date} null means the client's today; after it is a validation error (checked after access). */
	@Transactional(readOnly = true)
	public ClientOverviewResponse overview(CurrentUser caller, UUID clientId, LocalDate date, String language) {
		access.requireReadAccess(caller, clientId);
		LocalDate today = clientToday.of(clientId);
		LocalDate chosen = date == null ? today : date;
		if (chosen.isAfter(today)) {
			throw FieldValidationException.of("date", "OUT_OF_RANGE");
		}
		LocalDate weekStart = chosen.with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
		LocalDate weekEnd = weekStart.plusDays(6);

		boolean clientViewer = caller.role() == Role.CLIENT;
		CoachClient link = links.findCurrentByClientId(clientId).orElse(null);
		UUID currentCoachId = link == null ? null : link.getCoachId();
		// The client sees the current coach's workouts (all without a coach); a coach only their own.
		UUID workoutCoachId = clientViewer ? currentCoachId : caller.id();
		boolean canAct = clientViewer && link != null && link.getStatus() == RelationshipStatus.ACTIVE;
		ClientWorkoutSummary inProgress = clientViewer && currentCoachId != null
				? workouts.inProgress(clientId, currentCoachId, today).orElse(null) : null;

		// The client sees an in-progress workout in the banner; a coach has no banner, so it stays in the day's list.
		List<ClientWorkoutSummary> dayWorkouts = clientViewer ? workouts.onDate(clientId, workoutCoachId, chosen, today)
				: workouts.between(clientId, workoutCoachId, chosen, chosen, today);
		List<ClientWorkoutSummary> missed = clientViewer && chosen.equals(today)
				? workouts.missed(clientId, workoutCoachId, today.minusDays(ClientWorkoutService.MISSED_DAYS), today)
				: List.of();
		Map<UUID, List<ExerciseLine>> lines = exerciseLines
			.lines(Stream.concat(dayWorkouts.stream(), missed.stream())
				.map(ClientWorkoutSummary::id)
				.toList());

		DiaryDayResponse diaryDay = diary.day(caller, clientId, chosen, language);
		OverviewDayResponse day = new OverviewDayResponse(diaryDay.totals().eaten(), diaryDay.target(),
				meals(diaryDay), extras(diaryDay), withLines(dayWorkouts, lines), withLines(missed, lines));

		OverviewWeekResponse week = week(caller, clientId, weekStart, weekEnd, today, workoutCoachId);
		OverviewWeightResponse weight = measurements.weightOn(clientId, chosen)
			.map(w -> new OverviewWeightResponse(w.kg(), w.measuredOn(), w.changeKg(), w.comparedOn()))
			.orElse(null);
		return new ClientOverviewResponse(chosen, today, weekStart, canAct, inProgress, day, week, weight);
	}

	private OverviewWeekResponse week(CurrentUser caller, UUID clientId, LocalDate weekStart, LocalDate weekEnd,
			LocalDate today, UUID workoutCoachId) {
		DiaryRangeResponse range = diary.range(caller, clientId, weekStart, weekEnd);
		Map<LocalDate, BigDecimal> eaten = range.days()
			.stream()
			.collect(Collectors.toMap(d -> d.date(), d -> d.eaten().kcal()));
		Map<LocalDate, DayTargetResponse> dayTargets = targets.targetsByDay(clientId, weekStart, weekEnd);
		List<ClientWorkoutSummary> weekWorkouts = workouts.between(clientId, workoutCoachId, weekStart, weekEnd, today);
		Map<LocalDate, Boolean> completedOn = weekWorkouts.stream()
			.filter(w -> w.status() == WorkoutStatus.COMPLETED)
			.collect(Collectors.toMap(ClientWorkoutSummary::scheduledDate, w -> true, (a, b) -> a));

		List<OverviewWeekDayResponse> days = new ArrayList<>();
		for (int i = 0; i < 7; i++) {
			LocalDate d = weekStart.plusDays(i);
			BigDecimal kcal = d.isAfter(today) ? null : eaten.getOrDefault(d, BigDecimal.ZERO);
			DayTargetResponse target = dayTargets.get(d);
			days.add(new OverviewWeekDayResponse(d, kcal, target == null ? null : target.kcal(),
					completedOn.containsKey(d)));
		}
		long completed = weekWorkouts.stream().filter(w -> w.status() == WorkoutStatus.COMPLETED).count();
		OverviewNextWorkoutResponse next = workouts.firstPlannedFrom(clientId, workoutCoachId, today)
			.map(w -> new OverviewNextWorkoutResponse(w.id(), w.name(), w.scheduledDate()))
			.orElse(null);
		return new OverviewWeekResponse(days, (int) completed, weekWorkouts.size(), next);
	}

	private static List<OverviewWorkoutResponse> withLines(Collection<ClientWorkoutSummary> list,
			Map<UUID, List<ExerciseLine>> lines) {
		return list.stream().map(w -> {
			List<ExerciseLine> all = lines.getOrDefault(w.id(), List.of());
			List<ExerciseLineResponse> shown = all.stream()
				.limit(MAX_LINES)
				.map(l -> new ExerciseLineResponse(l.name(), l.sets(), l.reps(), l.kg()))
				.toList();
			return new OverviewWorkoutResponse(w, shown, all.size() - shown.size());
		}).toList();
	}

	/** Plan meals when the day has a plan, else the diary entries grouped by meal type. */
	private static List<OverviewMealResponse> meals(DiaryDayResponse diaryDay) {
		if (diaryDay.mealDay() != null) {
			return diaryDay.mealDay().meals().stream().map(ClientOverviewService::planMeal).toList();
		}
		Map<MealType, List<DiaryEntryResponse>> byType = new EnumMap<>(MealType.class);
		for (DiaryEntryResponse e : diaryDay.extras()) {
			byType.computeIfAbsent(e.mealType(), k -> new ArrayList<>()).add(e);
		}
		return byType.entrySet()
			.stream()
			.map(e -> meal(null, e.getKey(), e.getValue().stream().map(DiaryEntryResponse::name).toList(),
					sum(e.getValue().stream().map(x -> x.nutrients().kcal()).toList()), true))
			.toList();
	}

	private static OverviewMealResponse planMeal(MealResponse m) {
		List<String> foods = m.items()
			.stream()
			.filter(i -> !i.removed())
			.map(ClientOverviewService::itemName)
			.toList();
		return meal(m.name(), m.mealType(), foods, m.totals().kcal(), m.eatenAt() != null);
	}

	private static OverviewMealResponse meal(String name, MealType type, List<String> foods, BigDecimal kcal,
			boolean eaten) {
		List<String> shown = foods.stream().limit(MAX_LINES).toList();
		return new OverviewMealResponse(name, type, shown, foods.size() - shown.size(), kcal, eaten);
	}

	private static String itemName(MealItemResponse item) {
		return item.kind() == MealItemKind.FOOD ? item.foodName() : item.recipeTitle();
	}

	private static OverviewExtrasResponse extras(DiaryDayResponse diaryDay) {
		if (diaryDay.mealDay() == null) {
			return new OverviewExtrasResponse(0, BigDecimal.ZERO);
		}
		return new OverviewExtrasResponse(diaryDay.extras().size(),
				sum(diaryDay.extras().stream().map(e -> e.nutrients().kcal()).toList()));
	}

	private static BigDecimal sum(List<BigDecimal> values) {
		return values.stream().reduce(BigDecimal.ZERO, BigDecimal::add);
	}

}
