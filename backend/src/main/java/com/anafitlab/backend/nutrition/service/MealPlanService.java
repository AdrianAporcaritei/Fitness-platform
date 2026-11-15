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
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.nutrition.dto.MealItemRequest;
import com.anafitlab.backend.nutrition.dto.MealPlanCreateRequest;
import com.anafitlab.backend.nutrition.dto.MealPlanDayRequest;
import com.anafitlab.backend.nutrition.dto.MealPlanResponse;
import com.anafitlab.backend.nutrition.dto.MealRequest;
import com.anafitlab.backend.nutrition.entity.Food;
import com.anafitlab.backend.nutrition.entity.FoodSource;
import com.anafitlab.backend.nutrition.entity.Meal;
import com.anafitlab.backend.nutrition.entity.MealItem;
import com.anafitlab.backend.nutrition.entity.MealItemKind;
import com.anafitlab.backend.nutrition.entity.MealPlan;
import com.anafitlab.backend.nutrition.entity.MealPlanDay;
import com.anafitlab.backend.nutrition.entity.Recipe;
import com.anafitlab.backend.nutrition.entity.RecipeIngredient;
import com.anafitlab.backend.nutrition.repository.FoodRepository;
import com.anafitlab.backend.nutrition.repository.MealPlanRepository;
import com.anafitlab.backend.nutrition.repository.RecipeRepository;
import com.anafitlab.backend.nutrition.service.MealPlanContentValidator.ResolvedItem;
import com.anafitlab.backend.nutrition.service.MealPlanContentValidator.ResolvedMeal;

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

	MealPlanService(MealPlanRepository plans, FoodRepository foods, RecipeRepository recipes,
			MealPlanContentValidator validator, MealPlanCalculator calculator, MealPlanResponses responses,
			Clock clock) {
		this.plans = plans;
		this.foods = foods;
		this.recipes = recipes;
		this.validator = validator;
		this.calculator = calculator;
		this.responses = responses;
		this.clock = clock;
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
		MealPlan plan = loadOwn(caller, id);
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
			boolean library = f.getSource() == FoodSource.SYSTEM && f.getOwnerId() == null;
			boolean own = caller.id().equals(f.getOwnerId());
			if (f.getDeletedAt() == null && (library || own)) {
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
