package com.anafitlab.backend.workout.service;

import java.time.Clock;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.workout.dto.PlanWorkoutSummary;
import com.anafitlab.backend.workout.dto.WorkoutPlanPage;
import com.anafitlab.backend.workout.dto.WorkoutPlanRequest;
import com.anafitlab.backend.workout.dto.WorkoutPlanResponse;
import com.anafitlab.backend.workout.dto.WorkoutPlanSummary;
import com.anafitlab.backend.workout.entity.Workout;
import com.anafitlab.backend.workout.entity.WorkoutPlan;
import com.anafitlab.backend.workout.repository.WorkoutPlanQuery;
import com.anafitlab.backend.workout.repository.WorkoutPlanRepository;
import com.anafitlab.backend.workout.repository.WorkoutRepository;
import com.anafitlab.backend.workout.util.DuplicateNames;

@Service
public class WorkoutPlanService {

	private final WorkoutPlanRepository plans;

	private final WorkoutRepository workouts;

	private final WorkoutPlanQuery query;

	private final Clock clock;

	WorkoutPlanService(WorkoutPlanRepository plans, WorkoutRepository workouts, WorkoutPlanQuery query, Clock clock) {
		this.plans = plans;
		this.workouts = workouts;
		this.query = query;
		this.clock = clock;
	}

	@Transactional(readOnly = true)
	public WorkoutPlanPage list(CurrentUser coach, String q, int page, int size) {
		WorkoutPlanQuery.Result result = query.list(coach.id(), q, page, size);
		List<WorkoutPlanSummary> items = result.rows().stream()
			.map(r -> new WorkoutPlanSummary(r.id(), r.name(), r.description(), r.weeks(), r.workoutCount(),
					r.updatedAt()))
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
		return response(plans.findByIdAndCoachId(id, coach.id()).orElseThrow(WorkoutPlanService::notFound));
	}

	@Transactional
	public WorkoutPlanResponse update(CurrentUser coach, UUID id, WorkoutPlanRequest request) {
		WorkoutPlan plan = loadForUpdate(coach, id);
		plan.setName(request.name());
		plan.setDescription(request.description());
		plan.touch();
		return response(plans.saveAndFlush(plan));
	}

	@Transactional
	public void delete(CurrentUser coach, UUID id) {
		plans.delete(loadForUpdate(coach, id));
		plans.flush();
	}

	@Transactional
	public WorkoutPlanResponse duplicate(CurrentUser coach, UUID id) {
		WorkoutPlan source = plans.findByIdAndCoachId(id, coach.id()).orElseThrow(WorkoutPlanService::notFound);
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

	WorkoutPlan loadForUpdate(CurrentUser coach, UUID id) {
		return plans.findForUpdateByIdAndCoachId(id, coach.id()).orElseThrow(WorkoutPlanService::notFound);
	}

	WorkoutPlanResponse response(WorkoutPlan plan) {
		List<PlanWorkoutSummary> items = query.workouts(plan.getId()).stream()
			.map(r -> new PlanWorkoutSummary(r.id(), r.name(), r.dayIndex(), r.exerciseCount()))
			.toList();
		return new WorkoutPlanResponse(plan.getId(), plan.getName(), plan.getDescription(), plan.getWeeks(),
				plan.getCreatedAt(), plan.getUpdatedAt(), items);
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
		WorkoutContent.copyContent(source, copy);
		return copy;
	}

	private static ApiException notFound() {
		return new ApiException(HttpStatus.NOT_FOUND, "WORKOUT_PLAN_NOT_FOUND");
	}

}
