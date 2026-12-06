package com.anafitlab.backend.nutrition.service;

import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.time.temporal.TemporalAdjusters;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.TreeSet;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.client.entity.CoachClient;
import com.anafitlab.backend.client.repository.CoachClientRepository;
import com.anafitlab.backend.client.service.ClientAccessPolicy;
import com.anafitlab.backend.common.error.FieldValidationException;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.nutrition.dto.ClientMealDayResponse;
import com.anafitlab.backend.nutrition.dto.DayTargetResponse;
import com.anafitlab.backend.nutrition.dto.DiaryDayResponse;
import com.anafitlab.backend.nutrition.dto.DiaryDaySummaryResponse;
import com.anafitlab.backend.nutrition.dto.DiaryEntryResponse;
import com.anafitlab.backend.nutrition.dto.DiaryRangeResponse;
import com.anafitlab.backend.nutrition.dto.DiaryTotalsResponse;
import com.anafitlab.backend.nutrition.dto.MealResponse;
import com.anafitlab.backend.nutrition.dto.NutrientsResponse;
import com.anafitlab.backend.nutrition.entity.DiaryEntryKind;
import com.anafitlab.backend.nutrition.entity.Food;
import com.anafitlab.backend.nutrition.entity.FoodDiary;
import com.anafitlab.backend.nutrition.entity.FoodDiaryEntry;
import com.anafitlab.backend.nutrition.entity.MealPlan;
import com.anafitlab.backend.nutrition.entity.NutritionTarget;
import com.anafitlab.backend.nutrition.entity.Recipe;
import com.anafitlab.backend.nutrition.repository.ClientMealDayQuery;
import com.anafitlab.backend.nutrition.repository.FoodDiaryEntryRepository;
import com.anafitlab.backend.nutrition.repository.FoodDiaryRepository;
import com.anafitlab.backend.nutrition.repository.FoodRepository;
import com.anafitlab.backend.nutrition.repository.NutritionTargetRepository;
import com.anafitlab.backend.nutrition.repository.RecipeRepository;

/** The food diary reads: one day with its plan, ticks and extras, and a range of day summaries. */
@Service
public class DiaryService {

	/** The longest range, inclusive. */
	private static final int MAX_RANGE_DAYS = 62;

	private final ClientAccessPolicy access;

	private final ClientMealDayService mealDays;

	private final ClientMealPlanService plans;

	private final ClientMealDayQuery mealQuery;

	private final FoodDiaryRepository diaries;

	private final FoodDiaryEntryRepository entries;

	private final NutritionTargetRepository targets;

	private final FoodRepository foods;

	private final RecipeRepository recipes;

	private final CoachClientRepository links;

	private final DiaryWindow window;

	private final ClientMealEditGuard editGuard;

	DiaryService(ClientAccessPolicy access, ClientMealDayService mealDays, ClientMealPlanService plans,
			ClientMealDayQuery mealQuery, FoodDiaryRepository diaries, FoodDiaryEntryRepository entries,
			NutritionTargetRepository targets, FoodRepository foods, RecipeRepository recipes,
			CoachClientRepository links, DiaryWindow window, ClientMealEditGuard editGuard) {
		this.access = access;
		this.mealDays = mealDays;
		this.plans = plans;
		this.mealQuery = mealQuery;
		this.diaries = diaries;
		this.entries = entries;
		this.targets = targets;
		this.foods = foods;
		this.recipes = recipes;
		this.links = links;
		this.window = window;
		this.editGuard = editGuard;
	}

	@Transactional(readOnly = true)
	public DiaryDayResponse day(CurrentUser caller, UUID clientId, LocalDate date, String language) {
		access.requireReadAccess(caller, clientId);
		LocalDate today = window.today(clientId);
		ClientMealDayResponse mealDay = mealDays.findDay(caller, clientId, date, language).orElse(null);
		FoodDiary diary = diaries.findByClientIdAndDate(clientId, date).orElse(null);
		List<FoodDiaryEntry> extras = diary == null ? List.of() : orderedEntries(diary.getId());

		List<NutrientsResponse> ticked = mealDay == null ? List.of()
				: mealDay.meals().stream().filter(m -> m.eatenAt() != null).map(MealResponse::totals).toList();
		Nutrients eaten = DiaryTotals.eaten(ticked, extras);
		DiaryTotalsResponse totals = new DiaryTotalsResponse(response(eaten),
				mealDay == null ? null : mealDay.totals());
		DayTargetResponse target = mealDay != null ? mealDay.target()
				: targets.findFirstByClientIdAndValidFromLessThanEqualOrderByValidFromDesc(clientId, date)
					.map(DayTargetResponse::from)
					.orElse(null);
		boolean loggable = caller.role() == Role.CLIENT && DiaryWindow.loggable(today, date);
		boolean mealsTickable = loggable && mealDay != null && editGuard.clientRelationshipActive(clientId, mealDay.planId());
		return new DiaryDayResponse(date, today, loggable, mealDay, entryResponses(clientId, extras),
				diary == null ? null : diary.getNotes(), totals, target, mealsTickable);
	}

	/** Both dates null means Monday to Sunday of the client's today; only one of them is a validation error. */
	@Transactional(readOnly = true)
	public DiaryRangeResponse range(CurrentUser caller, UUID clientId, LocalDate from, LocalDate to) {
		List<MealPlan> visible = plans.visiblePlans(caller, clientId);
		if (from == null && to == null) {
			from = window.today(clientId).with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
			to = from.plusDays(6);
		}
		else if (from == null || to == null) {
			throw FieldValidationException.of(from == null ? "from" : "to", "REQUIRED");
		}
		else if (to.isBefore(from) || ChronoUnit.DAYS.between(from, to) >= MAX_RANGE_DAYS) {
			throw FieldValidationException.of("to", "OUT_OF_RANGE");
		}
		Map<LocalDate, Nutrients> ticked = mealQuery.tickedTotals(visible.stream().map(MealPlan::getId).toList(), from,
				to);
		Map<LocalDate, FoodDiary> diaryByDate = diaries.findByClientIdAndDateBetween(clientId, from, to)
			.stream()
			.collect(Collectors.toMap(FoodDiary::getDate, Function.identity()));
		Map<UUID, List<FoodDiaryEntry>> extrasByDiary = diaryByDate.isEmpty() ? Map.of()
				: entries.findByDiaryIdIn(diaryByDate.values().stream().map(FoodDiary::getId).toList())
					.stream()
					.collect(Collectors.groupingBy(FoodDiaryEntry::getDiaryId));
		List<NutritionTarget> clientTargets = targets.findByClientIdOrderByValidFromDesc(clientId);

		Set<LocalDate> dates = new TreeSet<>(ticked.keySet());
		dates.addAll(diaryByDate.keySet());
		List<DiaryDaySummaryResponse> days = new ArrayList<>();
		for (LocalDate date : dates) {
			FoodDiary diary = diaryByDate.get(date);
			List<FoodDiaryEntry> extras = diary == null ? List.of() : extrasByDiary.getOrDefault(diary.getId(), List.of());
			Nutrients tickedTotals = ticked.get(date);
			List<NutrientsResponse> tickedList = tickedTotals == null ? List.of()
					: List.of(MealPlanResponses.nutrients(tickedTotals));
			days.add(new DiaryDaySummaryResponse(date, response(DiaryTotals.eaten(tickedList, extras)),
					clientTargets.stream()
						.filter(t -> !t.getValidFrom().isAfter(date))
						.findFirst()
						.map(DayTargetResponse::from)
						.orElse(null)));
		}
		return new DiaryRangeResponse(from, to, days);
	}

	/** Extras by meal type (BREAKFAST, LUNCH, DINNER, SNACK), then position, then logging time. */
	private List<FoodDiaryEntry> orderedEntries(UUID diaryId) {
		return entries.findByDiaryIdOrderByMealTypeAscPositionAscLoggedAtAsc(diaryId)
			.stream()
			.sorted(Comparator.comparing(FoodDiaryEntry::getMealType)
				.thenComparingInt(FoodDiaryEntry::getPosition)
				.thenComparing(FoodDiaryEntry::getLoggedAt))
			.toList();
	}

	private List<DiaryEntryResponse> entryResponses(UUID clientId, List<FoodDiaryEntry> extras) {
		if (extras.isEmpty()) {
			return List.of();
		}
		Optional<UUID> coachId = links.findCurrentByClientId(clientId).map(CoachClient::getCoachId);
		Map<UUID, Food> foodsById = new HashMap<>();
		foods.findAllById(extras.stream().map(FoodDiaryEntry::getFoodId).filter(java.util.Objects::nonNull).toList())
			.forEach(f -> foodsById.put(f.getId(), f));
		Map<UUID, Recipe> recipesById = new HashMap<>();
		recipes.findAllById(extras.stream().map(FoodDiaryEntry::getRecipeId).filter(java.util.Objects::nonNull).toList())
			.forEach(r -> recipesById.put(r.getId(), r));
		return extras.stream().map(e -> {
			boolean editable;
			if (e.getKind() == DiaryEntryKind.FOOD) {
				Food food = e.getFoodId() == null ? null : foodsById.get(e.getFoodId());
				editable = food != null && DiarySources.allowedFood(clientId, coachId, food);
			}
			else {
				Recipe recipe = e.getRecipeId() == null ? null : recipesById.get(e.getRecipeId());
				editable = recipe != null && DiarySources.allowedRecipe(coachId, recipe);
			}
			return DiaryEntryResponse.of(e, editable);
		}).toList();
	}

	private static NutrientsResponse response(Nutrients n) {
		return MealPlanResponses.nutrients(n);
	}

}
