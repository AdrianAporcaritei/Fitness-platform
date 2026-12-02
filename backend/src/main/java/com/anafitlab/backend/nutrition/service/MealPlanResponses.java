package com.anafitlab.backend.nutrition.service;

import java.time.format.DateTimeFormatter;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;

import org.springframework.stereotype.Component;

import com.anafitlab.backend.nutrition.dto.FoodOwner;
import com.anafitlab.backend.nutrition.dto.MealItemIngredientResponse;
import com.anafitlab.backend.nutrition.dto.MealItemResponse;
import com.anafitlab.backend.nutrition.dto.MealPlanDayResponse;
import com.anafitlab.backend.nutrition.dto.MealPlanResponse;
import com.anafitlab.backend.nutrition.dto.MealResponse;
import com.anafitlab.backend.nutrition.dto.NutrientsResponse;
import com.anafitlab.backend.nutrition.entity.Meal;
import com.anafitlab.backend.nutrition.entity.MealItem;
import com.anafitlab.backend.nutrition.entity.MealItemIngredient;
import com.anafitlab.backend.nutrition.entity.MealItemKind;
import com.anafitlab.backend.nutrition.entity.MealPlan;
import com.anafitlab.backend.nutrition.entity.MealPlanDay;
import com.anafitlab.backend.nutrition.entity.Recipe;
import com.anafitlab.backend.nutrition.repository.FoodListQuery;
import com.anafitlab.backend.nutrition.repository.FoodListQuery.FoodRef;
import com.anafitlab.backend.nutrition.repository.RecipeRepository;

/** Builds the full MealPlan response: localized food names, recipe titles and computed totals. */
@Component
public class MealPlanResponses {

	private static final DateTimeFormatter HH_MM = DateTimeFormatter.ofPattern("HH:mm");

	private final FoodListQuery foodQuery;

	private final RecipeRepository recipes;

	MealPlanResponses(FoodListQuery foodQuery, RecipeRepository recipes) {
		this.foodQuery = foodQuery;
		this.recipes = recipes;
	}

	/** One food lookup and one recipe lookup for the whole tree. */
	public MealPlanResponse of(MealPlan plan, String language, UUID callerId) {
		Context context = context(plan.getDays(), language, callerId, null);
		List<MealPlanDayResponse> days = plan.getDays().stream().map(context::day).toList();
		return new MealPlanResponse(plan.getId(), plan.getName(), plan.getDescription(), plan.getCycleDays(), days,
				plan.getCreatedAt(), plan.getUpdatedAt());
	}

	/** The meals of one day, with one food lookup and one recipe lookup for that day. */
	public List<MealResponse> meals(MealPlanDay day, String language, UUID callerId, UUID clientId) {
		Context context = context(List.of(day), language, callerId, clientId);
		return day.getMeals().stream().map(context::meal).toList();
	}

	private Context context(List<MealPlanDay> days, String language, UUID callerId, UUID clientId) {
		Set<UUID> foodIds = new HashSet<>();
		Set<UUID> recipeIds = new HashSet<>();
		for (MealPlanDay day : days) {
			for (Meal meal : day.getMeals()) {
				for (MealItem item : meal.getItems()) {
					if (item.getKind() == MealItemKind.FOOD) {
						foodIds.add(item.getFoodId());
					}
					else {
						recipeIds.add(item.getRecipeId());
					}
					item.getIngredients().forEach(i -> foodIds.add(i.getFoodId()));
				}
			}
		}
		Map<UUID, FoodRef> refs = foodQuery.findRefs(foodIds, language);
		Map<UUID, Recipe> recipesById = recipes.findAllById(recipeIds)
			.stream()
			.collect(Collectors.toMap(Recipe::getId, Function.identity()));
		return new Context(refs, recipesById, callerId, clientId);
	}

	static NutrientsResponse nutrients(Nutrients n) {
		return new NutrientsResponse(n.kcal(), n.protein(), n.carbs(), n.fat(), n.fibre());
	}

	private record Context(Map<UUID, FoodRef> refs, Map<UUID, Recipe> recipes, UUID callerId, UUID clientId) {

		MealPlanDayResponse day(MealPlanDay day) {
			return new MealPlanDayResponse(day.getDayIndex(), day.getNotes(), day.getMeals().stream().map(this::meal).toList(),
					nutrients(MealPlanCalculator.dayTotals(day)));
		}

		MealResponse meal(Meal meal) {
			String time = meal.getTimeOfDay() == null ? null : meal.getTimeOfDay().format(HH_MM);
			return new MealResponse(meal.getId(), meal.getMealType(), meal.getName(), time,
					meal.getEatenAt(),
					meal.getItems().stream().map(this::item).toList(),
					nutrients(MealPlanCalculator.totals(meal.getItems())));
		}

		MealItemResponse item(MealItem item) {
			NutrientsResponse values = nutrients(MealPlanCalculator.values(item));
			List<MealItemIngredientResponse> ingredients = item.getIngredients().stream().map(this::ingredient).toList();
			if (item.getKind() == MealItemKind.FOOD) {
				FoodRef ref = refs.get(item.getFoodId());
				return new MealItemResponse(item.getId(), item.getKind(), item.getFoodId(), name(ref), owner(ref),
						deleted(ref), ref == null ? null : ref.portionName(), ref == null ? null : ref.portionG(),
						item.getQuantityG(), item.getPortionCount(), null, null, null, null, item.getOriginalQuantityG(),
						item.getOriginalPortionCount(), item.getOriginalServings(), item.getAddedByClient(),
						item.getRemoved(), values, ingredients);
			}
			Recipe recipe = recipes.get(item.getRecipeId());
			return new MealItemResponse(item.getId(), item.getKind(), null, null, null, null, null, null, null, null,
					item.getRecipeId(), recipe == null ? null : recipe.getTitle(),
					recipe == null || recipe.getDeletedAt() != null, item.getServings(),
					item.getOriginalQuantityG(), item.getOriginalPortionCount(), item.getOriginalServings(),
					item.getAddedByClient(), item.getRemoved(), values, ingredients);
		}

		MealItemIngredientResponse ingredient(MealItemIngredient i) {
			FoodRef ref = refs.get(i.getFoodId());
			return new MealItemIngredientResponse(i.getId(), i.getFoodId(), name(ref), owner(ref), deleted(ref),
					i.getQuantityG(), i.getPortionCount(), i.getOriginalQuantityG(), i.getAddedByClient(),
					i.getRemoved(), nutrients(MealPlanCalculator.values(i)));
		}

		private static String name(FoodRef ref) {
			return ref == null ? null : ref.name();
		}

		private FoodOwner owner(FoodRef ref) {
			return ref == null ? null : FoodOwner.relativeTo(ref.library(), ref.ownerId(), callerId, clientId);
		}

		private static boolean deleted(FoodRef ref) {
			return ref == null || ref.deleted();
		}

	}

}
