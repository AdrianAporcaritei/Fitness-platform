package com.anafitlab.backend.nutrition.service;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Clock;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;
import java.util.function.Supplier;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.auth.repository.AppUserRepository;
import com.anafitlab.backend.client.entity.CoachClient;
import com.anafitlab.backend.client.repository.CoachClientRepository;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.error.FieldValidationException;
import com.anafitlab.backend.common.error.FieldValidationException.FieldViolation;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.nutrition.dto.DiaryDayResponse;
import com.anafitlab.backend.nutrition.dto.DiaryEntryPatchRequest;
import com.anafitlab.backend.nutrition.dto.DiaryEntryRequest;
import com.anafitlab.backend.nutrition.entity.DiaryEntryKind;
import com.anafitlab.backend.nutrition.entity.Food;
import com.anafitlab.backend.nutrition.entity.FoodDiary;
import com.anafitlab.backend.nutrition.entity.FoodDiaryEntry;
import com.anafitlab.backend.nutrition.entity.Recipe;
import com.anafitlab.backend.nutrition.repository.FoodDiaryEntryRepository;
import com.anafitlab.backend.nutrition.repository.FoodDiaryRepository;
import com.anafitlab.backend.nutrition.repository.FoodListQuery;
import com.anafitlab.backend.nutrition.repository.FoodListQuery.FoodRef;
import com.anafitlab.backend.nutrition.repository.FoodRepository;
import com.anafitlab.backend.nutrition.repository.RecipeRepository;

import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;

/**
 * The client's diary writes: extras and the day's notes. Every call runs: client check, loggable window, then the
 * locks (the client's user row where a diary row may be created, then the diary row), then the change; it returns
 * the whole day.
 */
@Service
public class DiaryEntryService {

	/** The most extras one day may hold. */
	static final int MAX_ENTRIES = 60;

	private final DiaryWindow window;

	private final AppUserRepository users;

	private final FoodDiaryRepository diaries;

	private final FoodDiaryEntryRepository entries;

	private final FoodRepository foods;

	private final FoodListQuery foodQuery;

	private final RecipeRepository recipes;

	private final CoachClientRepository links;

	private final DiaryService day;

	private final Clock clock;

	@PersistenceContext
	private EntityManager entityManager;

	DiaryEntryService(DiaryWindow window, AppUserRepository users,
			FoodDiaryRepository diaries, FoodDiaryEntryRepository entries, FoodRepository foods,
			FoodListQuery foodQuery, RecipeRepository recipes, CoachClientRepository links, DiaryService day,
			Clock clock) {
		this.window = window;
		this.users = users;
		this.diaries = diaries;
		this.entries = entries;
		this.foods = foods;
		this.foodQuery = foodQuery;
		this.recipes = recipes;
		this.links = links;
		this.day = day;
		this.clock = clock;
	}

	@Transactional
	public DiaryDayResponse add(CurrentUser caller, UUID clientId, LocalDate date, DiaryEntryRequest request,
			String language) {
		DiaryAccess.requireClient(caller, clientId);
		window.requireLoggable(clientId, date);
		FoodDiary diary = lockedDiary(clientId, date, true);

		Optional<UUID> coachId = currentCoachId(clientId);
		FoodDiaryEntry entry = new FoodDiaryEntry();
		List<FieldViolation> errors = new ArrayList<>();
		if (request.foodId() != null && request.recipeId() != null) {
			throw FieldValidationException.of("foodId", "ONE_FIELD");
		}
		if (request.foodId() == null && request.recipeId() == null) {
			throw FieldValidationException.of("foodId", "REQUIRED");
		}
		if (request.foodId() != null) {
			if (request.servings() != null) {
				errors.add(new FieldViolation("servings", "NOT_ALLOWED"));
			}
			Food food = foods.findById(request.foodId()).orElse(null);
			if (food == null || !DiarySources.allowedFood(clientId, coachId, food)) {
				errors.add(new FieldViolation("foodId", "FOOD_NOT_ALLOWED"));
				food = null;
			}
			BigDecimal grams = FoodAmounts.grams(food, request.quantityG(), request.portionCount(), "", errors);
			if (!errors.isEmpty()) {
				throw new FieldValidationException(errors);
			}
			entry.setKind(DiaryEntryKind.FOOD);
			entry.setFoodId(food.getId());
			entry.setName(foodName(food.getId(), language));
			snapshotFood(entry, food, grams, request.portionCount());
			rejectOverflow(entry, request.portionCount() != null ? "portionCount" : "quantityG");
		}
		else {
			if (request.quantityG() != null) {
				errors.add(new FieldViolation("quantityG", "NOT_ALLOWED"));
			}
			if (request.portionCount() != null) {
				errors.add(new FieldViolation("portionCount", "NOT_ALLOWED"));
			}
			if (request.servings() == null) {
				errors.add(new FieldViolation("servings", "REQUIRED"));
			}
			Recipe recipe = recipes.findById(request.recipeId()).orElse(null);
			if (recipe == null || !DiarySources.allowedRecipe(coachId, recipe)) {
				errors.add(new FieldViolation("recipeId", "RECIPE_NOT_ALLOWED"));
			}
			if (!errors.isEmpty()) {
				throw new FieldValidationException(errors);
			}
			entry.setKind(DiaryEntryKind.RECIPE);
			entry.setRecipeId(recipe.getId());
			entry.setName(recipe.getTitle());
			snapshotRecipe(entry, recipe, request.servings());
			rejectOverflow(entry, "servings");
		}
		if (entries.countByDiaryId(diary.getId()) >= MAX_ENTRIES) {
			throw new ApiException(HttpStatus.CONFLICT, "DIARY_DAY_FULL");
		}
		entry.setDiaryId(diary.getId());
		entry.setMealType(request.mealType());
		entry.setPosition(entries.maxPosition(diary.getId(), request.mealType()) + 1);
		entry.setLoggedAt(clock.instant());
		entries.save(entry);
		return reply(caller, clientId, date, language);
	}

	@Transactional
	public DiaryDayResponse patch(CurrentUser caller, UUID clientId, LocalDate date, UUID entryId,
			DiaryEntryPatchRequest request, String language) {
		DiaryAccess.requireClient(caller, clientId);
		window.requireLoggable(clientId, date);
		if (request.isEmpty()) {
			throw FieldValidationException.of("mealType", "REQUIRED");
		}
		FoodDiaryEntry entry = lockedEntry(clientId, date, entryId);
		boolean amountGiven = request.quantityG() != null || request.portionCount() != null
				|| request.servings() != null;
		if (amountGiven) {
			changeAmount(entry, clientId, request);
		}
		if (request.mealType() != null && request.mealType() != entry.getMealType()) {
			entry.setPosition(entries.maxPosition(entry.getDiaryId(), request.mealType()) + 1);
			entry.setMealType(request.mealType());
		}
		return reply(caller, clientId, date, language);
	}

	@Transactional
	public DiaryDayResponse delete(CurrentUser caller, UUID clientId, LocalDate date, UUID entryId, String language) {
		DiaryAccess.requireClient(caller, clientId);
		window.requireLoggable(clientId, date);
		entries.delete(lockedEntry(clientId, date, entryId));
		return reply(caller, clientId, date, language);
	}

	/** Blank notes clear them; a day without a diary row and without notes stays without one. */
	@Transactional
	public DiaryDayResponse saveNotes(CurrentUser caller, UUID clientId, LocalDate date, String notes,
			String language) {
		DiaryAccess.requireClient(caller, clientId);
		window.requireLoggable(clientId, date);
		FoodDiary diary = lockedDiary(clientId, date, notes != null);
		if (diary != null) {
			diary.setNotes(notes);
		}
		return reply(caller, clientId, date, language);
	}

	/** The amount of an entry follows its current source; 409 when the source is gone or no longer allowed. */
	private void changeAmount(FoodDiaryEntry entry, UUID clientId, DiaryEntryPatchRequest request) {
		boolean food = entry.getKind() == DiaryEntryKind.FOOD;
		List<FieldViolation> errors = new ArrayList<>();
		if (food && request.servings() != null) {
			errors.add(new FieldViolation("servings", "NOT_ALLOWED"));
		}
		if (!food && request.quantityG() != null) {
			errors.add(new FieldViolation("quantityG", "NOT_ALLOWED"));
		}
		if (!food && request.portionCount() != null) {
			errors.add(new FieldViolation("portionCount", "NOT_ALLOWED"));
		}
		if (food && request.quantityG() != null && request.portionCount() != null) {
			errors.add(new FieldViolation("portionCount", "ONE_AMOUNT"));
		}
		if (!errors.isEmpty()) {
			throw new FieldValidationException(errors);
		}
		Optional<UUID> coachId = currentCoachId(clientId);
		if (food) {
			Food source = entry.getFoodId() == null ? null : foods.findById(entry.getFoodId()).orElse(null);
			if (source == null || !DiarySources.allowedFood(clientId, coachId, source)) {
				throw new ApiException(HttpStatus.CONFLICT, "DIARY_ENTRY_LOCKED");
			}
			BigDecimal grams = FoodAmounts.grams(source, request.quantityG(), request.portionCount(), "", errors);
			if (!errors.isEmpty()) {
				throw new FieldValidationException(errors);
			}
			snapshotFood(entry, source, grams, request.portionCount());
			rejectOverflow(entry, request.portionCount() != null ? "portionCount" : "quantityG");
		}
		else {
			Recipe source = entry.getRecipeId() == null ? null : recipes.findById(entry.getRecipeId()).orElse(null);
			if (source == null || !DiarySources.allowedRecipe(coachId, source)) {
				throw new ApiException(HttpStatus.CONFLICT, "DIARY_ENTRY_LOCKED");
			}
			snapshotRecipe(entry, source, request.servings());
			rejectOverflow(entry, "servings");
		}
	}

	/** The client's diary row for the date, locked; created when {@code create} (under the user-row lock). */
	private FoodDiary lockedDiary(UUID clientId, LocalDate date, boolean create) {
		users.findForUpdateById(clientId).orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "CLIENT_NOT_FOUND"));
		Optional<FoodDiary> existing = diaries.findForUpdateByClientIdAndDate(clientId, date);
		if (existing.isPresent() || !create) {
			return existing.orElse(null);
		}
		FoodDiary diary = new FoodDiary();
		diary.setClientId(clientId);
		diary.setDate(date);
		return diaries.saveAndFlush(diary);
	}

	/** The entry under the lock of its diary row; 404 when it is not on that client's date. */
	private FoodDiaryEntry lockedEntry(UUID clientId, LocalDate date, UUID entryId) {
		Supplier<ApiException> notFound = () -> new ApiException(HttpStatus.NOT_FOUND, "DIARY_ENTRY_NOT_FOUND");
		FoodDiary diary = diaries.findForUpdateByClientIdAndDate(clientId, date).orElseThrow(notFound);
		FoodDiaryEntry entry = entries.findById(entryId).orElseThrow(notFound);
		if (!diary.getId().equals(entry.getDiaryId())) {
			throw notFound.get();
		}
		return entry;
	}

	/** The coach of the client's current link (ACTIVE or PAUSED), if any. */
	private Optional<UUID> currentCoachId(UUID clientId) {
		return links.findCurrentByClientId(clientId).map(CoachClient::getCoachId);
	}

	private String foodName(UUID foodId, String language) {
		FoodRef ref = foodQuery.findRefs(Set.of(foodId), language).get(foodId);
		return ref == null ? foods.findById(foodId).orElseThrow().getName() : ref.name();
	}

	private static void snapshotFood(FoodDiaryEntry entry, Food food, BigDecimal grams, BigDecimal portionCount) {
		entry.setQuantityG(grams);
		entry.setPortionCount(portionCount);
		entry.setServings(null);
		apply(entry, NutritionMath.forFood(food, grams));
	}

	private static void snapshotRecipe(FoodDiaryEntry entry, Recipe recipe, BigDecimal servings) {
		entry.setServings(servings);
		apply(entry, new Nutrients(scaled(recipe.getKcal(), servings), scaled(recipe.getProteinG(), servings),
				scaled(recipe.getCarbsG(), servings), scaled(recipe.getFatG(), servings),
				scaled(recipe.getFibreG(), servings)));
	}

	private static BigDecimal scaled(BigDecimal perServing, BigDecimal servings) {
		return perServing.multiply(servings).setScale(1, RoundingMode.HALF_UP);
	}

	/** The snapshot columns are numeric(6,1): a larger amount is out of range, not a 500. */
	private static void rejectOverflow(FoodDiaryEntry entry, String field) {
		BigDecimal max = new BigDecimal("99999.9");
		for (BigDecimal v : new BigDecimal[] { entry.getKcal(), entry.getProteinG(), entry.getCarbsG(),
				entry.getFatG(), entry.getFibreG() }) {
			if (v != null && v.compareTo(max) > 0) {
				throw FieldValidationException.of(field, "OUT_OF_RANGE");
			}
		}
	}

	private static void apply(FoodDiaryEntry entry, Nutrients n) {
		entry.setKcal(n.kcal());
		entry.setProteinG(n.protein());
		entry.setCarbsG(n.carbs());
		entry.setFatG(n.fat());
		entry.setFibreG(n.fibre());
	}

	private DiaryDayResponse reply(CurrentUser caller, UUID clientId, LocalDate date, String language) {
		entityManager.flush();
		return day.day(caller, clientId, date, language);
	}

}
