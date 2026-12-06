package com.anafitlab.backend.nutrition.service;

import java.time.LocalDate;
import java.util.UUID;
import java.util.function.Supplier;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;

import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.repository.AppUserRepository;
import com.anafitlab.backend.client.entity.CoachClient;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.client.repository.CoachClientRepository;
import com.anafitlab.backend.client.service.ClientAccessPolicy;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.nutrition.entity.MealPlan;
import com.anafitlab.backend.nutrition.repository.MealPlanRepository;

/**
 * Who may edit a client's meal plan, and when. Callers run, in order: {@link #requireWriteAccess},
 * a scalar lookup of the plan id, {@link #lock}, load the target row, {@link #checkWindow}.
 */
@Component
public class ClientMealEditGuard {

	private final ClientAccessPolicy access;

	private final MealPlanRepository plans;

	private final CoachClientRepository links;

	private final AppUserRepository users;

	private final ClientDates dates;

	ClientMealEditGuard(ClientAccessPolicy access, MealPlanRepository plans, CoachClientRepository links,
			AppUserRepository users, ClientDates dates) {
		this.access = access;
		this.plans = plans;
		this.links = links;
		this.users = users;
		this.dates = dates;
	}

	/** Step 1: 404 CLIENT_NOT_FOUND; a PAUSED or ENDED coach fails here. */
	public void requireWriteAccess(CurrentUser caller, UUID clientId) {
		access.requireWriteAccess(caller, clientId);
	}

	/**
	 * Locks the client's plan. A coach other than the plan's gets {@code notFound}; a client whose current
	 * relationship is not ACTIVE with the plan's coach gets 409 RELATIONSHIP_NOT_ACTIVE.
	 */
	public MealPlan lock(CurrentUser caller, UUID clientId, UUID planId, Supplier<ApiException> notFound) {
		MealPlan plan = plans.findForUpdateByIdAndClientId(planId, clientId).orElseThrow(notFound);
		if (caller.role() == Role.COACH) {
			if (!caller.id().equals(plan.getCoachId())) {
				throw notFound.get();
			}
		}
		else if (!clientRelationshipActive(plan)) {
			throw new ApiException(HttpStatus.CONFLICT, "RELATIONSHIP_NOT_ACTIVE");
		}
		return plan;
	}

	/** 409 DAY_LOCKED when the date is before the caller's edit window (client: yesterday on, coach: today on). */
	public void checkWindow(CurrentUser caller, MealPlan plan, LocalDate date) {
		LocalDate today = dates.today(users.findById(plan.getClientId()).orElseThrow());
		if (date.isBefore(windowStart(caller, today))) {
			throw new ApiException(HttpStatus.CONFLICT, "DAY_LOCKED");
		}
	}

	/** The {@code editable} flag of a day: write access, own plan and inside the window; never throws. */
	public boolean canEdit(CurrentUser caller, MealPlan plan, LocalDate date, LocalDate today) {
		boolean allowed = switch (caller.role()) {
			case COACH -> access.canWrite(caller, plan.getClientId()) && caller.id().equals(plan.getCoachId());
			case CLIENT -> caller.id().equals(plan.getClientId()) && clientRelationshipActive(plan);
			case ADMIN -> false;
		};
		return allowed && !date.isBefore(windowStart(caller, today));
	}

	/** Whether the client's current relationship is ACTIVE with the coach of their plan {@code planId}; never throws. */
	public boolean clientRelationshipActive(UUID clientId, UUID planId) {
		return plans.findById(planId)
			.filter(plan -> plan.getClientId() != null && plan.getClientId().equals(clientId))
			.filter(this::clientRelationshipActive)
			.isPresent();
	}

	private static LocalDate windowStart(CurrentUser caller, LocalDate today) {
		return caller.role() == Role.CLIENT ? today.minusDays(1) : today;
	}

	private boolean clientRelationshipActive(MealPlan plan) {
		return links.findCurrentByClientId(plan.getClientId())
			.filter(link -> link.getStatus() == RelationshipStatus.ACTIVE && link.getCoachId().equals(plan.getCoachId()))
			.isPresent();
	}

}
