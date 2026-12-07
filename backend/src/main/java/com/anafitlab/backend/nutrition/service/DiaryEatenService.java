package com.anafitlab.backend.nutrition.service;

import java.time.Clock;
import java.time.LocalDate;
import java.util.UUID;
import java.util.function.Supplier;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.nutrition.dto.DiaryDayResponse;
import com.anafitlab.backend.nutrition.entity.Meal;
import com.anafitlab.backend.nutrition.entity.MealPlan;
import com.anafitlab.backend.nutrition.repository.MealPlanDayRepository;

import jakarta.persistence.EntityManager;
import jakarta.persistence.PersistenceContext;

/**
 * Ticks a planned meal as eaten. Takes only the plan lock (through the edit guard), never the diary locks, so it
 * cannot invert the lock order of the diary writes. The 6b edit window does not apply; the diary window does.
 */
@Service
public class DiaryEatenService {

	private final DiaryWindow window;

	private final MealPlanDayRepository planDays;

	private final ClientMealEditGuard guard;

	private final DiaryService day;

	private final Clock clock;

	@PersistenceContext
	private EntityManager entityManager;

	DiaryEatenService(DiaryWindow window, MealPlanDayRepository planDays, ClientMealEditGuard guard,
			DiaryService day, Clock clock) {
		this.window = window;
		this.planDays = planDays;
		this.guard = guard;
		this.day = day;
		this.clock = clock;
	}

	/** Ticking keeps the time of an earlier tick; unticking clears it. Returns the whole day. */
	@Transactional
	public DiaryDayResponse set(CurrentUser caller, UUID clientId, LocalDate date, UUID mealId, boolean eaten,
			String language) {
		DiaryAccess.requireClient(caller, clientId);
		window.requireLoggable(clientId, date);
		Supplier<ApiException> notFound = () -> new ApiException(HttpStatus.NOT_FOUND, "MEAL_NOT_FOUND");
		UUID planId = planDays.planIdOfMeal(mealId, clientId).orElseThrow(notFound);
		MealPlan plan = guard.lock(caller, clientId, planId, notFound);
		Meal meal = entityManager.find(Meal.class, mealId);
		if (meal == null || plan.getStartDate() == null
				|| !plan.getStartDate().plusDays(meal.getDay().getDayIndex()).equals(date)) {
			throw notFound.get();
		}
		if (!eaten) {
			meal.setEatenAt(null);
		}
		else if (meal.getEatenAt() == null) {
			meal.setEatenAt(clock.instant());
		}
		entityManager.flush();
		return day.day(caller, clientId, date, language);
	}

}
