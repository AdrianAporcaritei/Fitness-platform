package com.anafitlab.backend.nutrition.service;

import java.time.LocalDate;
import java.time.LocalTime;
import java.time.temporal.ChronoUnit;
import java.util.UUID;
import java.util.function.Supplier;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.error.FieldValidationException;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.nutrition.dto.ClientMealDayResponse;
import com.anafitlab.backend.nutrition.dto.ClientMealRequest;
import com.anafitlab.backend.nutrition.entity.Meal;
import com.anafitlab.backend.nutrition.entity.MealPlan;
import com.anafitlab.backend.nutrition.entity.MealPlanDay;
import com.anafitlab.backend.nutrition.repository.MealPlanDayRepository;
import com.anafitlab.backend.nutrition.repository.MealPlanRepository;

import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;

/**
 * The plan coach adds, changes and deletes the meals of a client's days. Same flow as the item edits: write access,
 * plan id, plan lock, target row, edit window, change; then it returns the edited day.
 */
@Service
public class ClientMealService {

	private final ClientMealEditGuard guard;

	private final MealPlanRepository plans;

	private final MealPlanDayRepository days;

	private final ClientMealDayService dayService;

	@PersistenceContext
	private EntityManager entityManager;

	ClientMealService(ClientMealEditGuard guard, MealPlanRepository plans, MealPlanDayRepository days,
			ClientMealDayService dayService) {
		this.guard = guard;
		this.plans = plans;
		this.days = days;
		this.dayService = dayService;
	}

	/** Adds an empty meal as the last meal of the day of this coach's plan covering the date. */
	@Transactional
	public ClientMealDayResponse addMeal(CurrentUser coach, UUID clientId, LocalDate date, ClientMealRequest request,
			String language) {
		guard.requireWriteAccess(coach, clientId);
		Supplier<ApiException> notFound = () -> new ApiException(HttpStatus.NOT_FOUND, "MEAL_DAY_NOT_FOUND");
		UUID planId = plans.planIdStartingOnOrBefore(clientId, coach.id(), date).orElseThrow(notFound);
		MealPlan plan = guard.lock(coach, clientId, planId, notFound);
		if (date.isAfter(ClientDates.endDate(plan))) {
			throw notFound.get();
		}
		int index = (int) ChronoUnit.DAYS.between(plan.getStartDate(), date);
		MealPlanDay day = days.findByPlanAndIndex(planId, index).orElseThrow(notFound);
		guard.checkWindow(coach, plan, date);
		if (day.getMeals().size() >= MealPlanContentValidator.MAX_MEALS) {
			throw FieldValidationException.of("meals", "TOO_MANY");
		}
		Meal meal = new Meal();
		meal.setDay(day);
		meal.setPosition(day.getMeals().stream().mapToInt(Meal::getPosition).max().orElse(0) + 1);
		apply(meal, request);
		day.getMeals().add(meal);
		return edited(coach, clientId, date, language);
	}

	/** Replaces the meal's type, name and time; its items are untouched. */
	@Transactional
	public ClientMealDayResponse updateMeal(CurrentUser coach, UUID clientId, UUID mealId, ClientMealRequest request,
			String language) {
		Meal meal = lockMeal(coach, clientId, mealId);
		apply(meal, request);
		return edited(coach, clientId, dateOf(meal), language);
	}

	/** Deletes the meal with all its items, including the ones the client added. */
	@Transactional
	public ClientMealDayResponse deleteMeal(CurrentUser coach, UUID clientId, UUID mealId, String language) {
		Meal meal = lockMeal(coach, clientId, mealId);
		LocalDate date = dateOf(meal);
		meal.getDay().getMeals().remove(meal);
		return edited(coach, clientId, date, language);
	}

	private Meal lockMeal(CurrentUser coach, UUID clientId, UUID mealId) {
		guard.requireWriteAccess(coach, clientId);
		Supplier<ApiException> notFound = () -> new ApiException(HttpStatus.NOT_FOUND, "MEAL_NOT_FOUND");
		UUID planId = days.planIdOfMeal(mealId, clientId).orElseThrow(notFound);
		MealPlan plan = guard.lock(coach, clientId, planId, notFound);
		Meal meal = entityManager.find(Meal.class, mealId);
		if (meal == null) {
			throw notFound.get();
		}
		guard.checkWindow(coach, plan, dateOf(meal));
		return meal;
	}

	private static void apply(Meal meal, ClientMealRequest request) {
		meal.setMealType(request.mealType());
		meal.setName(request.name());
		meal.setTimeOfDay(request.timeOfDay() == null ? null : LocalTime.parse(request.timeOfDay()));
	}

	private ClientMealDayResponse edited(CurrentUser coach, UUID clientId, LocalDate date, String language) {
		entityManager.flush();
		return dayService.day(coach, clientId, date, language);
	}

	private static LocalDate dateOf(Meal meal) {
		MealPlan plan = meal.getDay().getMealPlan();
		return plan.getStartDate().plusDays(meal.getDay().getDayIndex());
	}

}
