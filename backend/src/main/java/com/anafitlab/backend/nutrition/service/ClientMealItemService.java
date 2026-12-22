package com.anafitlab.backend.nutrition.service;

import java.math.BigDecimal;
import java.time.Clock;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.Collection;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.function.Function;
import java.util.function.Supplier;
import java.util.stream.Collectors;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.error.FieldValidationException;
import com.anafitlab.backend.common.error.FieldValidationException.FieldViolation;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.notification.dto.NotificationPayload;
import com.anafitlab.backend.notification.dto.NotificationType;
import com.anafitlab.backend.notification.service.NotificationService;
import com.anafitlab.backend.nutrition.dto.ClientMealDayResponse;
import com.anafitlab.backend.nutrition.dto.MealItemIngredientAddRequest;
import com.anafitlab.backend.nutrition.dto.MealItemIngredientPatchRequest;
import com.anafitlab.backend.nutrition.dto.MealItemPatchRequest;
import com.anafitlab.backend.nutrition.dto.MealItemRequest;
import com.anafitlab.backend.nutrition.entity.Food;
import com.anafitlab.backend.nutrition.entity.FoodSource;
import com.anafitlab.backend.nutrition.entity.Meal;
import com.anafitlab.backend.nutrition.entity.MealItem;
import com.anafitlab.backend.nutrition.entity.MealItemIngredient;
import com.anafitlab.backend.nutrition.entity.MealItemKind;
import com.anafitlab.backend.nutrition.entity.MealPlan;
import com.anafitlab.backend.nutrition.entity.Recipe;
import com.anafitlab.backend.nutrition.entity.RecipeIngredient;
import com.anafitlab.backend.nutrition.entity.RecipeVisibility;
import com.anafitlab.backend.nutrition.repository.FoodRepository;
import com.anafitlab.backend.nutrition.repository.MealPlanDayRepository;
import com.anafitlab.backend.nutrition.repository.RecipeRepository;
import com.anafitlab.backend.nutrition.service.MealPlanContentValidator.ResolvedItem;

import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;

/**
 * Edits of the items of a client's meal plan, by the client or the plan's coach. Every call runs: write access, the
 * plan id of the target, the plan lock, the target row, the edit window, the change; then it returns the edited day.
 * A client edit changes only the current values; a coach edit on a planned row also moves the planned ones.
 */
@Service
public class ClientMealItemService {

	/** The most ingredients one recipe item may hold. */
	private static final int MAX_INGREDIENTS = 50;

	/** The largest stored ingredient amount (the column's check constraint). */
	private static final BigDecimal MAX_INGREDIENT_G = BigDecimal.valueOf(100000);

	private final ClientMealEditGuard guard;

	private final MealPlanDayRepository days;

	private final FoodRepository foods;

	private final RecipeRepository recipes;

	private final MealPlanContentValidator validator;

	private final MealPlanCalculator calculator;

	private final ClientMealDayService dayService;

	private final NotificationService notifications;

	private final Clock clock;

	@PersistenceContext
	private EntityManager entityManager;

	ClientMealItemService(ClientMealEditGuard guard, MealPlanDayRepository days, FoodRepository foods,
			RecipeRepository recipes, MealPlanContentValidator validator, MealPlanCalculator calculator,
			ClientMealDayService dayService, NotificationService notifications,
			Clock clock) {
		this.guard = guard;
		this.days = days;
		this.foods = foods;
		this.recipes = recipes;
		this.validator = validator;
		this.calculator = calculator;
		this.dayService = dayService;
		this.notifications = notifications;
		this.clock = clock;
	}

	/** One change: grams or portions of a FOOD item, servings of a RECIPE item, or the client's removal. */
	@Transactional
	public ClientMealDayResponse patchItem(CurrentUser caller, UUID clientId, UUID id, MealItemPatchRequest request,
			String language) {
		if (request.fieldCount() != 1) {
			throw FieldValidationException.of("quantityG", "ONE_FIELD");
		}
		MealItem item = lockItem(caller, clientId, id);
		LocalDate date = dateOf(item.getMeal());
		boolean movesPlan = caller.role() == Role.COACH && !item.getAddedByClient();
		if (request.removed() != null) {
			if (caller.role() != Role.CLIENT || item.getAddedByClient()) {
				throw FieldValidationException.of("removed", "NOT_ALLOWED");
			}
			item.setRemoved(request.removed());
		}
		else if (item.getKind() == MealItemKind.FOOD) {
			changeFoodAmount(item, request, movesPlan);
		}
		else {
			changeServings(item, request, caller, movesPlan);
		}
		touch(item, caller);
		return edited(caller, clientId, date, language);
	}

	/** Adds a FOOD or RECIPE item as the meal's last item. */
	@Transactional
	public ClientMealDayResponse addItem(CurrentUser caller, UUID clientId, UUID mealId, MealItemRequest request,
			String language) {
		guard.requireWriteAccess(caller, clientId);
		Supplier<ApiException> notFound = () -> new ApiException(HttpStatus.NOT_FOUND, "MEAL_NOT_FOUND");
		UUID planId = days.planIdOfMeal(mealId, clientId).orElseThrow(notFound);
		MealPlan plan = guard.lock(caller, clientId, planId, notFound);
		Meal meal = entityManager.find(Meal.class, mealId);
		if (meal == null) {
			throw notFound.get();
		}
		LocalDate date = dateOf(meal);
		guard.checkWindow(caller, plan, date);
		if (meal.getItems().size() >= MealPlanContentValidator.MAX_ITEMS) {
			throw FieldValidationException.of("items", "TOO_MANY");
		}

		Map<UUID, Food> requestedFoods = request.kind() == MealItemKind.FOOD && request.foodId() != null
				? byId(foods.findAllById(Set.of(request.foodId())), Food::getId) : Map.of();
		Map<UUID, Recipe> requestedRecipes = request.kind() == MealItemKind.RECIPE && request.recipeId() != null
				? byId(recipes.findWithIngredientsByIdIn(Set.of(request.recipeId())), Recipe::getId) : Map.of();
		ResolvedItem resolved = validator.resolveItem(request, requestedFoods,
				allowedFoods(plan, requestedFoods.values()), requestedRecipes,
				allowedRecipes(plan, caller.role(), requestedRecipes.values()));

		MealItem item = new MealItem();
		item.setMeal(meal);
		item.setKind(resolved.kind());
		item.setPosition(meal.getItems().stream().mapToInt(MealItem::getPosition).max().orElse(0) + 1);
		if (resolved.kind() == MealItemKind.FOOD) {
			item.setPortionCount(resolved.portionCount());
			calculator.snapshotFood(item, resolved.food(), resolved.quantityG());
		}
		else {
			Set<UUID> ingredientFoodIds = resolved.recipe()
				.getIngredients()
				.stream()
				.map(RecipeIngredient::getFoodId)
				.collect(Collectors.toSet());
			calculator.snapshotRecipe(item, resolved.recipe(), byId(foods.findAllById(ingredientFoodIds), Food::getId),
					resolved.servings());
		}
		boolean byClient = caller.role() == Role.CLIENT;
		item.setAddedByClient(byClient);
		if (!byClient) {
			item.setOriginalQuantityG(item.getQuantityG());
			item.setOriginalPortionCount(item.getPortionCount());
			item.setOriginalServings(item.getServings());
		}
		for (MealItemIngredient ingredient : item.getIngredients()) {
			ingredient.setAddedByClient(byClient);
			ingredient.setOriginalQuantityG(byClient ? null : ingredient.getQuantityG());
			touch(ingredient, caller);
		}
		touch(item, caller);
		meal.getItems().add(item);
		return edited(caller, clientId, date, language);
	}

	/** The coach deletes any item; the client only items they added (a planned one is removed instead). */
	@Transactional
	public ClientMealDayResponse deleteItem(CurrentUser caller, UUID clientId, UUID id, String language) {
		MealItem item = lockItem(caller, clientId, id);
		Meal meal = item.getMeal();
		LocalDate date = dateOf(meal);
		if (caller.role() == Role.CLIENT && !item.getAddedByClient()) {
			throw new ApiException(HttpStatus.CONFLICT, "MEAL_ITEM_PLANNED");
		}
		meal.getItems().remove(item);
		return edited(caller, clientId, date, language);
	}

	/** One change to a recipe ingredient: grams, portions, or the client's removal. */
	@Transactional
	public ClientMealDayResponse patchIngredient(CurrentUser caller, UUID clientId, UUID id,
			MealItemIngredientPatchRequest request, String language) {
		if (request.fieldCount() != 1) {
			throw FieldValidationException.of("quantityG", "ONE_FIELD");
		}
		MealItemIngredient ingredient = lockIngredient(caller, clientId, id);
		MealItem item = ingredient.getMealItem();
		LocalDate date = dateOf(item.getMeal());
		if (request.removed() != null) {
			if (caller.role() != Role.CLIENT || ingredient.getAddedByClient()) {
				throw FieldValidationException.of("removed", "NOT_ALLOWED");
			}
			ingredient.setRemoved(request.removed());
		}
		else {
			Food food = foods.findById(ingredient.getFoodId()).orElseThrow();
			List<FieldViolation> errors = new ArrayList<>();
			BigDecimal grams = FoodAmounts.grams(food, request.quantityG(), request.portionCount(), "", errors);
			if (!errors.isEmpty()) {
				throw new FieldValidationException(errors);
			}
			ingredient.setPortionCount(request.portionCount());
			calculator.snapshotIngredient(ingredient, food, grams);
			if (caller.role() == Role.COACH && !ingredient.getAddedByClient()) {
				ingredient.setOriginalQuantityG(grams);
			}
		}
		touch(ingredient, caller);
		recomputed(item, caller);
		notifyCoach(caller, clientId, item.getMeal().getDay().getMealPlan(), date);
		return edited(caller, clientId, date, language);
	}

	/** Adds a food to a RECIPE item as its last ingredient. */
	@Transactional
	public ClientMealDayResponse addIngredient(CurrentUser caller, UUID clientId, UUID itemId,
			MealItemIngredientAddRequest request, String language) {
		MealItem item = lockItem(caller, clientId, itemId);
		if (item.getKind() != MealItemKind.RECIPE) {
			throw new ApiException(HttpStatus.NOT_FOUND, "MEAL_ITEM_NOT_FOUND");
		}
		LocalDate date = dateOf(item.getMeal());
		if (item.getIngredients().size() >= MAX_INGREDIENTS) {
			throw FieldValidationException.of("ingredients", "TOO_MANY");
		}
		MealPlan plan = item.getMeal().getDay().getMealPlan();
		Food food = foods.findById(request.foodId()).orElse(null);
		List<FieldViolation> errors = new ArrayList<>();
		if (food == null || !allowedFoods(plan, List.of(food)).contains(food.getId())) {
			errors.add(new FieldViolation("foodId", "FOOD_NOT_ALLOWED"));
			food = null;
		}
		BigDecimal grams = FoodAmounts.grams(food, request.quantityG(), request.portionCount(), "", errors);
		if (!errors.isEmpty()) {
			throw new FieldValidationException(errors);
		}
		boolean byClient = caller.role() == Role.CLIENT;
		MealItemIngredient ingredient = new MealItemIngredient();
		ingredient.setMealItem(item);
		ingredient.setPosition(item.getIngredients().stream().mapToInt(MealItemIngredient::getPosition).max().orElse(0) + 1);
		ingredient.setPortionCount(request.portionCount());
		calculator.snapshotIngredient(ingredient, food, grams);
		ingredient.setAddedByClient(byClient);
		ingredient.setOriginalQuantityG(byClient ? null : grams);
		touch(ingredient, caller);
		item.getIngredients().add(ingredient);
		recomputed(item, caller);
		notifyCoach(caller, clientId, plan, date);
		return edited(caller, clientId, date, language);
	}

	/** The coach deletes any ingredient; the client only ingredients they added (a planned one is removed instead). */
	@Transactional
	public ClientMealDayResponse deleteIngredient(CurrentUser caller, UUID clientId, UUID id, String language) {
		MealItemIngredient ingredient = lockIngredient(caller, clientId, id);
		MealItem item = ingredient.getMealItem();
		LocalDate date = dateOf(item.getMeal());
		if (caller.role() == Role.CLIENT && !ingredient.getAddedByClient()) {
			throw new ApiException(HttpStatus.CONFLICT, "MEAL_ITEM_PLANNED");
		}
		item.getIngredients().remove(ingredient);
		recomputed(item, caller);
		notifyCoach(caller, clientId, item.getMeal().getDay().getMealPlan(), date);
		return edited(caller, clientId, date, language);
	}

	/** The client's ingredient edits notify the plan's coach, once per edited day; the coach's own edits do not. */
	private void notifyCoach(CurrentUser caller, UUID clientId, MealPlan plan, LocalDate date) {
		if (caller.role() == Role.CLIENT) {
			notifications.notifyGrouped(caller.id(), plan.getCoachId(), NotificationType.RECIPE_CUSTOMIZED,
					NotificationPayload.recipeCustomized(date),
					NotificationService.groupKey(NotificationType.RECIPE_CUSTOMIZED, clientId, date));
		}
	}

	/**
	 * Foods allowed in a new row of the plan: live library foods, the client's own live foods and the plan coach's
	 * live foods.
	 */
	public static Set<UUID> allowedFoods(MealPlan plan, Collection<Food> loaded) {
		Set<UUID> allowed = new HashSet<>();
		for (Food f : loaded) {
			boolean library = f.getSource() == FoodSource.SYSTEM && f.getOwnerId() == null;
			boolean planOwners = plan.getClientId().equals(f.getOwnerId()) || plan.getCoachId().equals(f.getOwnerId());
			if (f.getDeletedAt() == null && (library || planOwners)) {
				allowed.add(f.getId());
			}
		}
		return allowed;
	}

	/** Recipes allowed in a new item: the plan coach's live recipes; a client only the shared ones. */
	public static Set<UUID> allowedRecipes(MealPlan plan, Role callerRole, Collection<Recipe> loaded) {
		Set<UUID> allowed = new HashSet<>();
		for (Recipe r : loaded) {
			boolean visible = callerRole != Role.CLIENT || r.getVisibility() == RecipeVisibility.SHARED_WITH_CLIENTS;
			if (r.getDeletedAt() == null && plan.getCoachId().equals(r.getOwnerId()) && visible) {
				allowed.add(r.getId());
			}
		}
		return allowed;
	}

	/** Access, plan lock, then the item and its edit window; the item is loaded only under the lock. */
	private MealItem lockItem(CurrentUser caller, UUID clientId, UUID id) {
		guard.requireWriteAccess(caller, clientId);
		Supplier<ApiException> notFound = () -> new ApiException(HttpStatus.NOT_FOUND, "MEAL_ITEM_NOT_FOUND");
		UUID planId = days.planIdOfItem(id, clientId).orElseThrow(notFound);
		MealPlan plan = guard.lock(caller, clientId, planId, notFound);
		MealItem item = entityManager.find(MealItem.class, id);
		if (item == null) {
			throw notFound.get();
		}
		guard.checkWindow(caller, plan, dateOf(item.getMeal()));
		return item;
	}

	/** Access, plan lock, then the ingredient and its edit window; the ingredient is loaded only under the lock. */
	private MealItemIngredient lockIngredient(CurrentUser caller, UUID clientId, UUID id) {
		guard.requireWriteAccess(caller, clientId);
		Supplier<ApiException> notFound = () -> new ApiException(HttpStatus.NOT_FOUND, "MEAL_ITEM_NOT_FOUND");
		UUID planId = days.planIdOfIngredient(id, clientId).orElseThrow(notFound);
		MealPlan plan = guard.lock(caller, clientId, planId, notFound);
		MealItemIngredient ingredient = entityManager.find(MealItemIngredient.class, id);
		if (ingredient == null) {
			throw notFound.get();
		}
		guard.checkWindow(caller, plan, dateOf(ingredient.getMealItem().getMeal()));
		return ingredient;
	}

	/** The item's values follow its non-removed ingredients. */
	private void recomputed(MealItem item, CurrentUser caller) {
		calculator.applyRecipeSum(item);
		touch(item, caller);
	}

	private void changeFoodAmount(MealItem item, MealItemPatchRequest request, boolean movesPlan) {
		if (request.servings() != null) {
			throw FieldValidationException.of("servings", "NOT_ALLOWED");
		}
		// The food as it is now, even if it was deleted since (snapshots).
		Food food = foods.findById(item.getFoodId()).orElseThrow();
		List<FieldViolation> errors = new ArrayList<>();
		BigDecimal grams = FoodAmounts.grams(food, request.quantityG(), request.portionCount(), "", errors);
		if (!errors.isEmpty()) {
			throw new FieldValidationException(errors);
		}
		item.setPortionCount(request.portionCount());
		calculator.snapshotFood(item, food, grams);
		if (movesPlan) {
			item.setOriginalQuantityG(item.getQuantityG());
			item.setOriginalPortionCount(item.getPortionCount());
		}
	}

	/**
	 * Rescales every non-removed ingredient by new / old servings from its food as it is now and drops its portions;
	 * removed ingredients keep their grams. The item's values become the sum of its non-removed ingredients.
	 */
	private void changeServings(MealItem item, MealItemPatchRequest request, CurrentUser caller, boolean movesPlan) {
		if (request.quantityG() != null || request.portionCount() != null) {
			throw FieldValidationException.of(request.quantityG() != null ? "quantityG" : "portionCount",
					"NOT_ALLOWED");
		}
		BigDecimal oldServings = item.getServings();
		BigDecimal newServings = request.servings();
		List<MealItemIngredient> rescaled = item.getIngredients().stream().filter(g -> !g.getRemoved()).toList();
		Map<UUID, Food> ingredientFoods = byId(
				foods.findAllById(rescaled.stream().map(MealItemIngredient::getFoodId).collect(Collectors.toSet())),
				Food::getId);
		for (MealItemIngredient ingredient : rescaled) {
			BigDecimal grams = NutritionMath.rescale(ingredient.getQuantityG(), newServings, oldServings);
			if (grams.compareTo(MAX_INGREDIENT_G) > 0) {
				throw FieldValidationException.of("servings", "OUT_OF_RANGE");
			}
			calculator.snapshotIngredient(ingredient, ingredientFoods.get(ingredient.getFoodId()), grams);
			ingredient.setPortionCount(null);
			if (movesPlan && !ingredient.getAddedByClient()) {
				ingredient.setOriginalQuantityG(grams);
			}
			touch(ingredient, caller);
		}
		item.setServings(newServings);
		calculator.applyRecipeSum(item);
		if (movesPlan) {
			item.setOriginalServings(newServings);
		}
	}

	private ClientMealDayResponse edited(CurrentUser caller, UUID clientId, LocalDate date, String language) {
		entityManager.flush();
		return dayService.day(caller, clientId, date, language);
	}

	private void touch(MealItem item, CurrentUser caller) {
		item.setModifiedBy(caller.id());
		item.setModifiedAt(clock.instant());
	}

	private void touch(MealItemIngredient ingredient, CurrentUser caller) {
		ingredient.setModifiedBy(caller.id());
		ingredient.setModifiedAt(clock.instant());
	}

	private static LocalDate dateOf(Meal meal) {
		MealPlan plan = meal.getDay().getMealPlan();
		return plan.getStartDate().plusDays(meal.getDay().getDayIndex());
	}

	private static <T> Map<UUID, T> byId(List<T> rows, Function<T, UUID> id) {
		return rows.stream().collect(Collectors.toMap(id, Function.identity()));
	}

}
