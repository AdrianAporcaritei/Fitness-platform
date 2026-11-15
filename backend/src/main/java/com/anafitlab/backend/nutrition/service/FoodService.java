package com.anafitlab.backend.nutrition.service;

import java.math.BigDecimal;
import java.time.Clock;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.UUID;

import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.client.entity.CoachClient;
import com.anafitlab.backend.client.repository.CoachClientRepository;
import com.anafitlab.backend.client.service.ClientAccessPolicy;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.error.FieldValidationException;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.nutrition.dto.FoodListScope;
import com.anafitlab.backend.nutrition.dto.FoodOwner;
import com.anafitlab.backend.nutrition.dto.FoodPage;
import com.anafitlab.backend.nutrition.dto.FoodRequest;
import com.anafitlab.backend.nutrition.dto.FoodResponse;
import com.anafitlab.backend.nutrition.entity.Food;
import com.anafitlab.backend.nutrition.entity.FoodSource;
import com.anafitlab.backend.nutrition.repository.FoodListQuery;
import com.anafitlab.backend.nutrition.repository.FoodRepository;
import com.anafitlab.backend.nutrition.repository.FoodUsageQuery;

@Service
public class FoodService {

	private final FoodRepository foods;

	private final FoodListQuery query;

	private final CoachClientRepository links;

	private final ClientAccessPolicy access;

	private final Clock clock;

	private final RecipeCalculator recipeCalculator;

	private final FoodUsageQuery usage;

	FoodService(FoodRepository foods, FoodListQuery query, CoachClientRepository links, ClientAccessPolicy access,
			Clock clock, RecipeCalculator recipeCalculator, FoodUsageQuery usage) {
		this.foods = foods;
		this.query = query;
		this.links = links;
		this.access = access;
		this.clock = clock;
		this.recipeCalculator = recipeCalculator;
		this.usage = usage;
	}

	/** The caller's own foods, plus (scope ALL) their coach's or the given client's; see the contract. */
	@Transactional(readOnly = true)
	public FoodPage list(CurrentUser caller, String q, UUID clientId, FoodListScope scope, String language,
			int page, int size) {
		if (clientId != null) {
			access.requireReadAccess(caller, clientId);
		}
		Set<UUID> owners = new HashSet<>();
		if (scope != FoodListScope.LIBRARY) {
			owners.add(caller.id());
		}
		if (scope == FoodListScope.ALL) {
			if (caller.role() == Role.CLIENT) {
				links.findCurrentByClientId(caller.id()).map(CoachClient::getCoachId).ifPresent(owners::add);
			}
			else if (clientId != null) {
				owners.add(clientId);
			}
		}
		FoodOwner other = caller.role() == Role.CLIENT ? FoodOwner.COACH : FoodOwner.CLIENT;
		FoodListQuery.Result result = query.find(owners, scope != FoodListScope.MINE, language, q, page, size);
		List<FoodResponse> items = result.rows().stream()
			.map(r -> FoodResponse.of(r, r.ownerId() == null ? FoodOwner.LIBRARY
					: caller.id().equals(r.ownerId()) ? FoodOwner.OWN : other))
			.toList();
		int totalPages = (int) ((result.total() + size - 1) / size);
		return new FoodPage(items, page, size, result.total(), totalPages);
	}

	@Transactional
	public FoodResponse create(CurrentUser caller, FoodRequest request) {
		checkCrossFields(request);
		Food food = new Food();
		food.setOwnerId(caller.id());
		food.setSource(caller.role() == Role.COACH ? FoodSource.COACH : FoodSource.CLIENT);
		apply(food, request);
		return FoodResponse.of(foods.saveAndFlush(food), FoodOwner.OWN);
	}

	/** Copies a built-in food, named in the caller's language, into the caller's own foods. */
	@Transactional
	public FoodResponse copy(CurrentUser caller, UUID id, String language) {
		FoodListQuery.Row source = query.findLibraryFood(id, language)
			.orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "FOOD_NOT_FOUND"));
		Food food = new Food();
		food.setOwnerId(caller.id());
		food.setSource(caller.role() == Role.COACH ? FoodSource.COACH : FoodSource.CLIENT);
		food.setName(source.name());
		food.setKcal100g(source.kcal100g());
		food.setProtein100g(source.protein100g());
		food.setCarbs100g(source.carbs100g());
		food.setFat100g(source.fat100g());
		food.setFibre100g(source.fibre100g());
		food.setPortionName(source.portionName());
		food.setPortionG(source.portionG());
		return FoodResponse.of(foods.saveAndFlush(food), FoodOwner.OWN);
	}

	@Transactional
	public FoodResponse update(CurrentUser caller, UUID id, FoodRequest request) {
		Food food = loadOwn(caller, id);
		checkCrossFields(request);
		BigDecimal previousPortionG = food.getPortionG();
		apply(food, request);
		recipeCalculator.foodChanged(food, previousPortionG);
		return FoodResponse.of(foods.saveAndFlush(food), FoodOwner.OWN);
	}

	/** A coach's food is soft-deleted; a client's is removed, unless something still references it. */
	@Transactional
	public void delete(CurrentUser caller, UUID id) {
		Food food = loadOwn(caller, id);
		if (food.getSource() == FoodSource.COACH) {
			food.setDeletedAt(clock.instant());
			return;
		}
		// The food foreign keys are deferred, so a violation would only surface at commit: check first.
		if (usage.isUsed(id)) {
			throw new ApiException(HttpStatus.CONFLICT, "FOOD_IN_USE");
		}
		try {
			foods.delete(food);
			foods.flush();
		}
		catch (DataIntegrityViolationException e) {
			throw new ApiException(HttpStatus.CONFLICT, "FOOD_IN_USE");
		}
	}

	private Food loadOwn(CurrentUser caller, UUID id) {
		return foods.findById(id)
			.filter(f -> caller.id().equals(f.getOwnerId()) && f.getDeletedAt() == null)
			.orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "FOOD_NOT_FOUND"));
	}

	private static void checkCrossFields(FoodRequest r) {
		if (r.protein100g().add(r.carbs100g()).add(r.fat100g()).compareTo(BigDecimal.valueOf(100)) > 0) {
			throw FieldValidationException.of("fat100g", "MACROS_OVER_100");
		}
		if (r.portionName() != null && r.portionG() == null) {
			throw FieldValidationException.of("portionG", "REQUIRED");
		}
		if (r.portionName() == null && r.portionG() != null) {
			throw FieldValidationException.of("portionName", "REQUIRED");
		}
	}

	private static void apply(Food food, FoodRequest r) {
		food.setName(r.name());
		food.setKcal100g(r.kcal100g());
		food.setProtein100g(r.protein100g());
		food.setCarbs100g(r.carbs100g());
		food.setFat100g(r.fat100g());
		food.setFibre100g(r.fibre100g());
		food.setPortionName(r.portionName());
		food.setPortionG(r.portionG());
	}

}
