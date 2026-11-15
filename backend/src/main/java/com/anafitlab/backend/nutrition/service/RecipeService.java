package com.anafitlab.backend.nutrition.service;

import java.time.Clock;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.client.entity.CoachClient;
import com.anafitlab.backend.client.repository.CoachClientRepository;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.nutrition.dto.RecipeIngredientRequest;
import com.anafitlab.backend.nutrition.dto.RecipePage;
import com.anafitlab.backend.nutrition.dto.RecipeRequest;
import com.anafitlab.backend.nutrition.dto.RecipeResponse;
import com.anafitlab.backend.nutrition.dto.RecipeSummary;
import com.anafitlab.backend.nutrition.entity.Food;
import com.anafitlab.backend.nutrition.entity.FoodSource;
import com.anafitlab.backend.nutrition.entity.Recipe;
import com.anafitlab.backend.nutrition.entity.RecipeIngredient;
import com.anafitlab.backend.nutrition.entity.RecipeVisibility;
import com.anafitlab.backend.nutrition.repository.FoodListQuery;
import com.anafitlab.backend.nutrition.repository.FoodListQuery.FoodRef;
import com.anafitlab.backend.nutrition.repository.FoodRepository;
import com.anafitlab.backend.nutrition.repository.RecipeListQuery;
import com.anafitlab.backend.nutrition.repository.RecipeRepository;
import com.anafitlab.backend.nutrition.service.RecipeContentValidator.ResolvedIngredient;

@Service
public class RecipeService {

	private final RecipeRepository recipes;

	private final FoodRepository foods;

	private final FoodListQuery foodQuery;

	private final RecipeListQuery query;

	private final CoachClientRepository links;

	private final RecipeContentValidator validator;

	private final RecipeCalculator calculator;

	private final Clock clock;

	RecipeService(RecipeRepository recipes, FoodRepository foods, FoodListQuery foodQuery, RecipeListQuery query,
			CoachClientRepository links, RecipeContentValidator validator, RecipeCalculator calculator, Clock clock) {
		this.recipes = recipes;
		this.foods = foods;
		this.foodQuery = foodQuery;
		this.query = query;
		this.links = links;
		this.validator = validator;
		this.calculator = calculator;
		this.clock = clock;
	}

	@Transactional(readOnly = true)
	public RecipePage list(CurrentUser caller, String q, int page, int size) {
		Optional<UUID> owner = visibleOwner(caller);
		RecipeListQuery.Result result = owner.isEmpty() ? new RecipeListQuery.Result(List.of(), 0)
				: query.find(owner.get(), caller.role() == Role.CLIENT, q, page, size);
		int totalPages = (int) ((result.total() + size - 1) / size);
		return new RecipePage(result.rows().stream().map(RecipeSummary::of).toList(), page, size, result.total(),
				totalPages);
	}

	@Transactional(readOnly = true)
	public RecipeResponse get(CurrentUser caller, UUID id, String language) {
		return response(caller, loadVisible(caller, id), language);
	}

	@Transactional
	public RecipeResponse create(CurrentUser caller, RecipeRequest request, String language) {
		validator.checkShape(request);
		Recipe recipe = new Recipe();
		recipe.setOwnerId(caller.id());
		recipe.setLanguage(language);
		fill(recipe, caller, request);
		return response(caller, recipes.saveAndFlush(recipe), language);
	}

	@Transactional
	public RecipeResponse update(CurrentUser caller, UUID id, RecipeRequest request, String language) {
		validator.checkShape(request);
		Recipe recipe = loadOwn(caller, id);
		fill(recipe, caller, request);
		recipe.touch(clock.instant());
		return response(caller, recipes.saveAndFlush(recipe), language);
	}

	@Transactional
	public void delete(CurrentUser caller, UUID id) {
		loadOwn(caller, id).setDeletedAt(clock.instant());
	}

	private void fill(Recipe recipe, CurrentUser caller, RecipeRequest request) {
		Set<UUID> requested = request.ingredients().stream().map(RecipeIngredientRequest::foodId).filter(java.util.Objects::nonNull).collect(Collectors.toSet());
		Map<UUID, Food> loaded = foods.findAllById(requested).stream().collect(Collectors.toMap(Food::getId, Function.identity()));
		Set<UUID> allowed = new HashSet<>();
		for (Food f : loaded.values()) {
			boolean library = f.getSource() == FoodSource.SYSTEM && f.getOwnerId() == null;
			boolean own = caller.id().equals(f.getOwnerId());
			if (f.getDeletedAt() == null && (library || own)) {
				allowed.add(f.getId());
			}
		}
		for (RecipeIngredient current : recipe.getIngredients()) {
			allowed.add(current.getFoodId());
		}
		List<ResolvedIngredient> resolved = validator.resolve(request, loaded, allowed);

		recipe.setTitle(request.title());
		recipe.setDescription(request.description());
		recipe.setInstructions(request.instructions());
		recipe.setServings(request.servings());
		recipe.setPrepMinutes(request.prepMinutes());
		recipe.setCookMinutes(request.cookMinutes());
		recipe.setVisibility(request.visibility());
		recipe.getIngredients().clear();
		int position = 1;
		for (ResolvedIngredient r : resolved) {
			RecipeIngredient ingredient = new RecipeIngredient();
			ingredient.setRecipe(recipe);
			ingredient.setFoodId(r.food().getId());
			ingredient.setQuantityG(r.quantityG());
			ingredient.setPortionCount(r.portionCount());
			ingredient.setPosition(position++);
			calculator.applyValues(ingredient, r.food());
			recipe.getIngredients().add(ingredient);
		}
		calculator.applyTotals(recipe);
	}

	private RecipeResponse response(CurrentUser caller, Recipe recipe, String language) {
		Set<UUID> ids = recipe.getIngredients().stream().map(RecipeIngredient::getFoodId).collect(Collectors.toSet());
		Map<UUID, FoodRef> refs = foodQuery.findRefs(ids, language);
		return RecipeResponse.of(recipe, refs, caller.id());
	}

	/** The coach whose recipes the caller can see: themselves, or a client's current coach. */
	private Optional<UUID> visibleOwner(CurrentUser caller) {
		if (caller.role() == Role.CLIENT) {
			return links.findCurrentByClientId(caller.id()).map(CoachClient::getCoachId);
		}
		return Optional.of(caller.id());
	}

	private Recipe loadVisible(CurrentUser caller, UUID id) {
		Optional<UUID> owner = visibleOwner(caller);
		return recipes.findById(id)
			.filter(r -> r.getDeletedAt() == null && owner.isPresent() && owner.get().equals(r.getOwnerId())
					&& (caller.role() != Role.CLIENT || r.getVisibility() == RecipeVisibility.SHARED_WITH_CLIENTS))
			.orElseThrow(RecipeService::notFound);
	}

	private Recipe loadOwn(CurrentUser caller, UUID id) {
		return recipes.findById(id)
			.filter(r -> r.getDeletedAt() == null && caller.id().equals(r.getOwnerId()))
			.orElseThrow(RecipeService::notFound);
	}

	private static ApiException notFound() {
		return new ApiException(HttpStatus.NOT_FOUND, "RECIPE_NOT_FOUND");
	}

}
