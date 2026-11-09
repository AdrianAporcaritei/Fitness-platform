package com.anafitlab.backend.workout.service;

import java.time.Clock;
import java.time.Instant;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.repository.AppUserRepository;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.client.service.ClientAccessPolicy;
import com.anafitlab.backend.profile.service.ClientToday;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.workout.dto.PlanWorkoutSummary;
import com.anafitlab.backend.workout.dto.WorkoutPlanPage;
import com.anafitlab.backend.workout.dto.WorkoutPlanRequest;
import com.anafitlab.backend.workout.dto.WorkoutPlanResponse;
import com.anafitlab.backend.workout.dto.WorkoutPlanKind;
import com.anafitlab.backend.workout.dto.WorkoutPlanSummary;
import com.anafitlab.backend.workout.entity.Workout;
import com.anafitlab.backend.workout.entity.WorkoutPlan;
import com.anafitlab.backend.workout.entity.WorkoutStatus;
import com.anafitlab.backend.workout.repository.WorkoutPlanQuery;
import com.anafitlab.backend.workout.repository.WorkoutPlanRepository;
import com.anafitlab.backend.workout.repository.WorkoutRepository;
import com.anafitlab.backend.workout.util.DuplicateNames;
import com.anafitlab.backend.workout.util.PlanDays;

@Service
public class WorkoutPlanService {

	private final WorkoutPlanRepository plans;

	private final WorkoutRepository workouts;

	private final WorkoutPlanQuery query;

	private final Clock clock;

	private final AppUserRepository users;

	private final ClientAccessPolicy access;

	private final ClientToday clientToday;

	WorkoutPlanService(WorkoutPlanRepository plans, WorkoutRepository workouts, WorkoutPlanQuery query, Clock clock,
			AppUserRepository users, ClientAccessPolicy access, ClientToday clientToday) {
		this.clientToday = clientToday;
		this.users = users;
		this.access = access;
		this.plans = plans;
		this.workouts = workouts;
		this.query = query;
		this.clock = clock;
	}

	@Transactional(readOnly = true)
	public WorkoutPlanPage list(CurrentUser coach, WorkoutPlanKind kind, UUID clientId, String q, int page,
			int size) {
		WorkoutPlanQuery.Result result = query.list(coach.id(), kind, clientId, q, page, size);
		List<WorkoutPlanSummary> items = result.rows().stream()
			.map(r -> new WorkoutPlanSummary(r.id(), r.name(), r.description(), r.weeks(), r.workoutCount(),
					r.updatedAt(), r.clientId(), r.clientFirstName(), r.clientLastName(), r.startDate(),
					r.startDate() == null ? null : PlanDays.endDate(r.startDate(), r.weeks()), r.status(),
					r.sourceTemplateId(), r.relationshipStatus()))
			.toList();
		int totalPages = (int) ((result.total() + size - 1) / size);
		return new WorkoutPlanPage(items, page, size, result.total(), totalPages);
	}

	@Transactional
	public WorkoutPlanResponse create(CurrentUser coach, WorkoutPlanRequest request) {
		WorkoutPlan plan = new WorkoutPlan();
		plan.setCoachId(coach.id());
		plan.setName(request.name());
		plan.setDescription(request.description());
		return response(plans.saveAndFlush(plan));
	}

	@Transactional(readOnly = true)
	public WorkoutPlanResponse get(CurrentUser coach, UUID id) {
		return response(loadForRead(coach, id));
	}

	/** A plan of the coach; a client plan only while the client is still ACTIVE or PAUSED. */
	WorkoutPlan loadForRead(CurrentUser coach, UUID id) {
		WorkoutPlan plan = plans.findByIdAndCoachId(id, coach.id()).orElseThrow(WorkoutPlanService::notFound);
		if (!plan.isTemplate() && access.relationshipStatus(coach, plan.getClientId()).isEmpty()) {
			throw notFound();
		}
		return plan;
	}

	void requireTemplate(WorkoutPlan plan) {
		if (!plan.isTemplate()) {
			throw new ApiException(HttpStatus.CONFLICT, "PLAN_NOT_TEMPLATE");
		}
	}

	@Transactional
	public WorkoutPlanResponse update(CurrentUser coach, UUID id, WorkoutPlanRequest request) {
		WorkoutPlan plan = loadForWrite(coach, id);
		plan.setName(request.name());
		plan.setDescription(request.description());
		plan.touch();
		return response(plans.saveAndFlush(plan));
	}

	@Transactional
	public void delete(CurrentUser coach, UUID id) {
		WorkoutPlan plan = loadForUpdate(coach, id);
		if (!plan.isTemplate()) {
			if (!access.canWrite(coach, plan.getClientId())) {
				throw notFound();
			}
			// Lock order plan -> workouts: a client's start in flight commits before the check below reads it.
			workouts.lockByWorkoutPlanId(plan.getId());
			if (workouts.existsByWorkoutPlanIdAndStatusNot(plan.getId(), WorkoutStatus.PLANNED)) {
				throw new ApiException(HttpStatus.CONFLICT, "PLAN_HAS_HISTORY");
			}
		}
		plans.delete(plan);
		plans.flush();
	}

	@Transactional
	public WorkoutPlanResponse duplicate(CurrentUser coach, UUID id) {
		WorkoutPlan source = loadForUpdate(coach, id);
		requireTemplate(source);
		WorkoutPlan copy = new WorkoutPlan();
		copy.setCoachId(coach.id());
		copy.setName(DuplicateNames.copyOf(source.getName()));
		copy.setDescription(source.getDescription());
		copy.setWeeks(source.getWeeks());
		copy = plans.saveAndFlush(copy);

		// Order inside a day is created_at then id, so the copies get strictly increasing timestamps.
		Instant now = clock.instant().truncatedTo(ChronoUnit.MICROS);
		List<Workout> sources = workouts.findByWorkoutPlanIdOrderByDayIndexAscCreatedAtAscIdAsc(source.getId());
		for (int i = 0; i < sources.size(); i++) {
			Workout original = sources.get(i);
			workouts.save(copyInto(original, copy, original.getDayIndex(), now.plus(i, ChronoUnit.MICROS)));
		}
		workouts.flush();
		return response(copy);
	}

	@Transactional
	public WorkoutPlanResponse addWeek(CurrentUser coach, UUID id) {
		WorkoutPlan plan = loadForWrite(coach, id);
		requireRoomForWeek(plan);
		plan.setWeeks(plan.getWeeks() + 1);
		plan.touch();
		return response(plans.saveAndFlush(plan));
	}

	@Transactional
	public WorkoutPlanResponse duplicateWeek(CurrentUser coach, UUID id, int week) {
		WorkoutPlan plan = loadForWrite(coach, id);
		requireWeek(plan, week);
		requireRoomForWeek(plan);
		int offset = (plan.getWeeks() - week + 1) * PlanDays.DAYS_PER_WEEK;
		Instant now = clock.instant().truncatedTo(ChronoUnit.MICROS);
		List<Workout> sources = workouts.findByWorkoutPlanIdAndDayIndexBetweenOrderByDayIndexAscCreatedAtAscIdAsc(
				plan.getId(), PlanDays.firstDay(week), PlanDays.firstDay(week) + PlanDays.DAYS_PER_WEEK - 1);
		for (int i = 0; i < sources.size(); i++) {
			Workout original = sources.get(i);
			workouts.save(copyInto(original, plan, original.getDayIndex() + offset, now.plus(i, ChronoUnit.MICROS)));
		}
		plan.setWeeks(plan.getWeeks() + 1);
		plan.touch();
		return response(plans.saveAndFlush(plan));
	}

	@Transactional
	public WorkoutPlanResponse deleteWeek(CurrentUser coach, UUID id, int week) {
		WorkoutPlan plan = loadForWrite(coach, id);
		requireWeek(plan, week);
		if (plan.getWeeks() == 1) {
			throw new ApiException(HttpStatus.CONFLICT, "PLAN_LAST_WEEK");
		}
		int first = PlanDays.firstDay(week);
		// Checked before any write: the week's workouts would be deleted and later ones shifted. The workout rows
		// are locked first (plan -> workouts) so a client's start in flight commits before the check reads it.
		if (!plan.isTemplate()) {
			workouts.lockByWorkoutPlanId(plan.getId());
			if (workouts.existsByWorkoutPlanIdAndDayIndexGreaterThanEqualAndStatusNot(plan.getId(), first,
					WorkoutStatus.PLANNED)) {
				throw new ApiException(HttpStatus.CONFLICT, "WORKOUT_NOT_PLANNED");
			}
		}
		// Save the plan first: the bulk queries below clear the persistence context and detach it.
		plan.setWeeks(plan.getWeeks() - 1);
		plan.touch();
		plans.saveAndFlush(plan);
		workouts.deleteDays(plan.getId(), first, first + PlanDays.DAYS_PER_WEEK - 1);
		workouts.shiftDays(plan.getId(), PlanDays.firstDay(week + 1), -PlanDays.DAYS_PER_WEEK);
		return response(plan);
	}

	private static void requireWeek(WorkoutPlan plan, int week) {
		if (week < 1 || week > plan.getWeeks()) {
			throw notFound();
		}
	}

	private static void requireRoomForWeek(WorkoutPlan plan) {
		if (plan.getWeeks() >= PlanDays.MAX_WEEKS) {
			throw new ApiException(HttpStatus.CONFLICT, "PLAN_MAX_WEEKS");
		}
	}

	/** Like {@link #loadForWrite}, for operations that only exist on client plans (a template is a 404). */
	WorkoutPlan loadClientPlanForWrite(CurrentUser coach, UUID id) {
		WorkoutPlan plan = loadForWrite(coach, id);
		if (plan.isTemplate()) {
			throw notFound();
		}
		return plan;
	}

	WorkoutPlan loadForUpdate(CurrentUser coach, UUID id) {
		return plans.findForUpdateByIdAndCoachId(id, coach.id()).orElseThrow(WorkoutPlanService::notFound);
	}

	/**
	 * The coach's plan, locked, for a write: a client plan needs write access to its client (else 404)
	 * and must not be ended (409 {@code PLAN_ENDED}). Templates only need to be the coach's.
	 */
	WorkoutPlan loadForWrite(CurrentUser coach, UUID id) {
		WorkoutPlan plan = loadForUpdate(coach, id);
		if (!plan.isTemplate()) {
			if (!access.canWrite(coach, plan.getClientId())) {
				throw notFound();
			}
			if (plan.isEnded()) {
				throw new ApiException(HttpStatus.CONFLICT, "PLAN_ENDED");
			}
		}
		return plan;
	}

	WorkoutPlanResponse response(WorkoutPlan plan) {
		Map<UUID, LocalDate> todays = new HashMap<>();
		List<PlanWorkoutSummary> items = query.workouts(plan.getId()).stream()
			.map(r -> new PlanWorkoutSummary(r.id(), r.name(), r.dayIndex(), r.exerciseCount(), r.scheduledDate(),
					r.status(), r.clientId() != null && WorkoutTransitions.missed(r.status(), r.scheduledDate(),
							todays.computeIfAbsent(r.clientId(), clientToday::of)),
					r.rating()))
			.toList();
		String firstName = null;
		String lastName = null;
		RelationshipStatus relationship = null;
		if (!plan.isTemplate()) {
			AppUser client = users.findById(plan.getClientId()).orElse(null);
			if (client != null) {
				firstName = client.getFirstName();
				lastName = client.getLastName();
			}
			// The plan's owner is its coach, so look the relationship up for that pair.
			relationship = access.relationshipStatus(new CurrentUser(plan.getCoachId(), Role.COACH), plan.getClientId())
				.orElse(null);
		}
		return new WorkoutPlanResponse(plan.getId(), plan.getName(), plan.getDescription(), plan.getWeeks(),
				plan.getCreatedAt(), plan.getUpdatedAt(), plan.getClientId(), firstName, lastName, plan.getStartDate(),
				plan.endDate(), plan.getStatus(), plan.getSourceTemplateId(), relationship, items);
	}

	/** A new, unsaved plan workout: the source's name, description and content on the given day. */
	Workout copyInto(Workout source, WorkoutPlan plan, int dayIndex, Instant createdAt) {
		Workout copy = new Workout();
		copy.setCoachId(plan.getCoachId());
		copy.setName(source.getName());
		copy.setDescription(source.getDescription());
		copy.setWorkoutPlanId(plan.getId());
		copy.setDayIndex(dayIndex);
		copy.setCreatedAt(createdAt);
		if (!plan.isTemplate()) {
			copy.setClientId(plan.getClientId());
			copy.setScheduledDate(PlanDays.dateOf(plan.getStartDate(), dayIndex));
			copy.setStatus(WorkoutStatus.PLANNED);
		}
		WorkoutContent.copyContent(source, copy);
		return copy;
	}

	private static ApiException notFound() {
		return new ApiException(HttpStatus.NOT_FOUND, "WORKOUT_PLAN_NOT_FOUND");
	}

}
