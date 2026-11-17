package com.anafitlab.backend.nutrition.service;

import java.time.Clock;
import java.util.Collection;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;

import org.springframework.http.HttpStatus;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.common.util.DuplicateNames;
import com.anafitlab.backend.nutrition.dto.MealItemRequest;
import com.anafitlab.backend.nutrition.dto.MealPlanDetailsRequest;
import com.anafitlab.backend.nutrition.dto.MealPlanPage;
import com.anafitlab.backend.nutrition.dto.MealPlanSummary;
import com.anafitlab.backend.nutrition.dto.MealPlanCreateRequest;
import com.anafitlab.backend.nutrition.dto.MealPlanDayRequest;
import com.anafitlab.backend.nutrition.dto.MealPlanResponse;
import com.anafitlab.backend.nutrition.dto.MealRequest;
import com.anafitlab.backend.nutrition.entity.Food;
import com.anafitlab.backend.nutrition.entity.Meal;
import com.anafitlab.backend.nutrition.entity.MealItem;
import com.anafitlab.backend.nutrition.entity.MealItemKind;
import com.anafitlab.backend.nutrition.entity.MealPlan;
import com.anafitlab.backend.nutrition.entity.MealPlanDay;
import com.anafitlab.backend.nutrition.entity.Recipe;
import com.anafitlab.backend.nutrition.entity.RecipeIngredient;
import com.anafitlab.backend.nutrition.repository.FoodRepository;
import com.anafitlab.backend.nutrition.repository.MealPlanListQuery;
import com.anafitlab.backend.nutrition.repository.MealPlanRepository;
import com.anafitlab.backend.nutrition.repository.RecipeRepository;
import com.anafitlab.backend.nutrition.service.MealPlanContentValidator.ResolvedItem;
import com.anafitlab.backend.nutrition.service.MealPlanContentValidator.ResolvedMeal;

import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;

/** A coach's meal-plan templates (client_id null). */
@Service
public class MealPlanService {

	private final MealPlanRepository plans;

	private final FoodRepository foods;

	private final RecipeRepository recipes;

	private final MealPlanContentValidator validator;

	private final MealPlanCalculator calculator;

	private final MealPlanResponses responses;

	private final Clock clock;

	private final MealPlanListQuery listQuery;

	private final NamedParameterJdbcTemplate jdbc;

	@PersistenceContext
	private EntityManager entityManager;

	/** Days a template can have (decision #47). */
	private static final int MAX_DAYS = 14;

	MealPlanService(MealPlanRepository plans, FoodRepository foods, RecipeRepository recipes,
			MealPlanContentValidator validator, MealPlanCalculator calculator, MealPlanResponses responses,
			Clock clock, MealPlanListQuery listQuery, NamedParameterJdbcTemplate jdbc) {
		this.plans = plans;
		this.foods = foods;
		this.recipes = recipes;
		this.validator = validator;
		this.calculator = calculator;
		this.responses = responses;
		this.clock = clock;
		this.listQuery = listQuery;
		this.jdbc = jdbc;
	}

	@Transactional
	public MealPlanResponse create(CurrentUser caller, MealPlanCreateRequest request, String language) {
		MealPlan plan = new MealPlan();
		plan.setCoachId(caller.id());
		plan.setName(request.name());
		plan.setDescription(request.description());
		plan.setCycleDays(request.cycleDays());
		for (int i = 0; i < request.cycleDays(); i++) {
			MealPlanDay day = new MealPlanDay();
			day.setMealPlan(plan);
			day.setDayIndex(i);
			plan.getDays().add(day);
		}
		return responses.of(plans.saveAndFlush(plan), language, caller.id());
	}

	@Transactional(readOnly = true)
	public MealPlanResponse get(CurrentUser caller, UUID id, String language) {
		return responses.of(loadOwn(caller, id), language, caller.id());
	}

	/** Full replacement of a day; every item gets a fresh snapshot of its food or recipe. */
	@Transactional
	public MealPlanResponse saveDay(CurrentUser caller, UUID id, int dayIndex, MealPlanDayRequest request,
			String language) {
		// Locked like the day operations: the full-row UPDATE from touch() must not write back a stale cycle_days.
		MealPlan plan = loadOwnForUpdate(caller, id);
		MealPlanDay day = requireDay(plan, dayIndex);
		validator.checkShape(request);

		Set<UUID> foodIds = new HashSet<>();
		Set<UUID> recipeIds = new HashSet<>();
		for (MealRequest meal : request.meals()) {
			for (MealItemRequest item : meal.items()) {
				if (item.kind() == MealItemKind.FOOD && item.foodId() != null) {
					foodIds.add(item.foodId());
				}
				else if (item.kind() == MealItemKind.RECIPE && item.recipeId() != null) {
					recipeIds.add(item.recipeId());
				}
			}
		}
		Map<UUID, Food> requestedFoods = byId(foods.findAllById(foodIds), Food::getId);
		Map<UUID, Recipe> requestedRecipes = byId(recipes.findWithIngredientsByIdIn(recipeIds), Recipe::getId);
		Set<UUID> allowedFoods = allowedFoods(caller, requestedFoods.values(), day);
		Set<UUID> allowedRecipes = allowedRecipes(caller, requestedRecipes.values(), day);
		Set<UUID> ingredientFoodIds = requestedRecipes.values()
			.stream()
			.filter(r -> allowedRecipes.contains(r.getId()))
			.flatMap(r -> r.getIngredients().stream())
			.map(RecipeIngredient::getFoodId)
			.collect(Collectors.toSet());
		Map<UUID, Food> ingredientFoods = byId(foods.findAllById(ingredientFoodIds), Food::getId);

		List<ResolvedMeal> resolved = validator.resolve(request, requestedFoods, allowedFoods, requestedRecipes,
				allowedRecipes);

		day.setNotes(request.notes());
		day.getMeals().clear();
		int mealPosition = 1;
		for (ResolvedMeal r : resolved) {
			Meal meal = new Meal();
			meal.setDay(day);
			meal.setMealType(r.type());
			meal.setName(r.name());
			meal.setTimeOfDay(r.time());
			meal.setPosition(mealPosition++);
			int itemPosition = 1;
			for (ResolvedItem ri : r.items()) {
				MealItem item = new MealItem();
				item.setMeal(meal);
				item.setKind(ri.kind());
				item.setPosition(itemPosition++);
				if (ri.kind() == MealItemKind.FOOD) {
					item.setPortionCount(ri.portionCount());
					calculator.snapshotFood(item, ri.food(), ri.quantityG());
				}
				else {
					calculator.snapshotRecipe(item, ri.recipe(), ingredientFoods, ri.servings());
				}
				meal.getItems().add(item);
			}
			day.getMeals().add(meal);
		}
		plan.touch(clock.instant());
		return responses.of(plans.saveAndFlush(plan), language, caller.id());
	}

	@Transactional(readOnly = true)
	public MealPlanPage list(CurrentUser caller, String q, int page, int size) {
		MealPlanListQuery.Result result = listQuery.find(caller.id(), q, page, size);
		int totalPages = (int) ((result.total() + size - 1) / size);
		return new MealPlanPage(result.rows().stream().map(MealPlanSummary::of).toList(), page, size, result.total(),
				totalPages);
	}

	@Transactional
	public MealPlanResponse updateDetails(CurrentUser caller, UUID id, MealPlanDetailsRequest request,
			String language) {
		MealPlan plan = loadOwnForUpdate(caller, id);
		plan.setName(request.name());
		plan.setDescription(request.description());
		plan.touch(clock.instant());
		return responses.of(plans.saveAndFlush(plan), language, caller.id());
	}

	/** Hard delete; the cascade removes days, meals, items and ingredients. */
	@Transactional
	public void delete(CurrentUser caller, UUID id) {
		plans.delete(loadOwn(caller, id));
		plans.flush();
	}

	@Transactional
	public MealPlanResponse duplicate(CurrentUser caller, UUID id, String language) {
		MealPlan source = loadOwn(caller, id);
		MealPlan copy = new MealPlan();
		copy.setCoachId(caller.id());
		copy.setName(DuplicateNames.copyOf(source.getName()));
		copy.setDescription(source.getDescription());
		copy.setCycleDays(source.getCycleDays());
		for (MealPlanDay day : source.getDays()) {
			MealPlanDay dayCopy = MealPlanDays.copyDay(day, day.getDayIndex());
			dayCopy.setMealPlan(copy);
			copy.getDays().add(dayCopy);
		}
		return responses.of(plans.saveAndFlush(copy), language, caller.id());
	}

	@Transactional
	public MealPlanResponse addDay(CurrentUser caller, UUID id, String language) {
		MealPlan plan = loadOwnForUpdate(caller, id);
		requireRoom(plan);
		MealPlanDay day = new MealPlanDay();
		day.setMealPlan(plan);
		day.setDayIndex(plan.getCycleDays());
		plan.getDays().add(day);
		return grown(plan, caller, language);
	}

	@Transactional
	public MealPlanResponse duplicateDay(CurrentUser caller, UUID id, int dayIndex, String language) {
		MealPlan plan = loadOwnForUpdate(caller, id);
		MealPlanDay source = requireDay(plan, dayIndex);
		requireRoom(plan);
		MealPlanDay copy = MealPlanDays.copyDay(source, plan.getCycleDays());
		copy.setMealPlan(plan);
		plan.getDays().add(copy);
		return grown(plan, caller, language);
	}

	/** Deletes the day and shifts the later days down by one; the plan keeps at least one day. */
	@Transactional
	public MealPlanResponse deleteDay(CurrentUser caller, UUID id, int dayIndex, String language) {
		MealPlan plan = loadOwnForUpdate(caller, id);
		MealPlanDay day = requireDay(plan, dayIndex);
		if (plan.getCycleDays() <= 1) {
			throw new ApiException(HttpStatus.CONFLICT, "MEAL_PLAN_LAST_DAY");
		}
		plan.getDays().remove(day);
		plans.flush();
		// The unique (plan, day_index) is deferrable, so one statement shifts every later day.
		jdbc.update("UPDATE meal_plan_day SET day_index = day_index - 1 WHERE meal_plan_id = :plan"
				+ " AND day_index > :index", new MapSqlParameterSource(
						"plan", plan.getId()).addValue("index", dayIndex));
		plan.setCycleDays(plan.getCycleDays() - 1);
		plan.touch(clock.instant());
		plans.saveAndFlush(plan);
		// Day indexes changed under the loaded entities; read the plan again.
		entityManager.clear();
		return responses.of(loadOwn(caller, id), language, caller.id());
	}

	private MealPlanResponse grown(MealPlan plan, CurrentUser caller, String language) {
		plan.setCycleDays(plan.getCycleDays() + 1);
		plan.touch(clock.instant());
		return responses.of(plans.saveAndFlush(plan), language, caller.id());
	}

	private static void requireRoom(MealPlan plan) {
		if (plan.getCycleDays() >= MAX_DAYS) {
			throw new ApiException(HttpStatus.CONFLICT, "MEAL_PLAN_MAX_DAYS");
		}
	}

	/** The caller's own template, locked against concurrent changes, or 404 MEAL_PLAN_NOT_FOUND. */
	MealPlan loadOwnForUpdate(CurrentUser caller, UUID id) {
		return plans.findForUpdateByIdAndCoachIdAndClientIdIsNull(id, caller.id())
			.orElseThrow(MealPlanService::notFound);
	}

	/** The caller's own template, or 404 MEAL_PLAN_NOT_FOUND. */
	public MealPlan loadOwn(CurrentUser caller, UUID id) {
		return plans.findByIdAndCoachIdAndClientIdIsNull(id, caller.id()).orElseThrow(MealPlanService::notFound);
	}

	/** The day with this index, or 404 MEAL_PLAN_NOT_FOUND. */
	public MealPlanDay requireDay(MealPlan plan, int dayIndex) {
		return plan.getDays()
			.stream()
			.filter(d -> d.getDayIndex() == dayIndex)
			.findFirst()
			.orElseThrow(MealPlanService::notFound);
	}

	/** Own live foods, library foods, and any food already used by a FOOD item of this day (decision #47). */
	private static Set<UUID> allowedFoods(CurrentUser caller, Collection<Food> loaded, MealPlanDay day) {
		Set<UUID> allowed = new HashSet<>();
		for (Food f : loaded) {
			if (FoodAccess.usableBy(caller.id(), f)) {
				allowed.add(f.getId());
			}
		}
		day.getMeals()
			.forEach(m -> m.getItems()
				.stream()
				.filter(i -> i.getKind() == MealItemKind.FOOD)
				.forEach(i -> allowed.add(i.getFoodId())));
		return allowed;
	}

	/** Own live recipes, and any recipe already used by a RECIPE item of this day (decision #47). */
	private static Set<UUID> allowedRecipes(CurrentUser caller, Collection<Recipe> loaded, MealPlanDay day) {
		Set<UUID> allowed = new HashSet<>();
		for (Recipe r : loaded) {
			if (r.getDeletedAt() == null && caller.id().equals(r.getOwnerId())) {
				allowed.add(r.getId());
			}
		}
		day.getMeals()
			.forEach(m -> m.getItems()
				.stream()
				.filter(i -> i.getKind() == MealItemKind.RECIPE)
				.forEach(i -> allowed.add(i.getRecipeId())));
		return allowed;
	}

	private static <T> Map<UUID, T> byId(List<T> rows, Function<T, UUID> id) {
		return rows.stream().collect(Collectors.toMap(id, Function.identity()));
	}

	private static ApiException notFound() {
		return new ApiException(HttpStatus.NOT_FOUND, "MEAL_PLAN_NOT_FOUND");
	}

}
