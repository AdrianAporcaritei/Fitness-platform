package com.anafitlab.backend.workout.service;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.workout.dto.WorkoutListItem;
import com.anafitlab.backend.workout.dto.WorkoutListPage;
import com.anafitlab.backend.workout.repository.WorkoutListQuery;

@Service
public class WorkoutListService {

	private final WorkoutListQuery query;

	WorkoutListService(WorkoutListQuery query) {
		this.query = query;
	}

	/** The coach's own workouts, searched and paginated; see {@link WorkoutListQuery}. */
	@Transactional(readOnly = true)
	public WorkoutListPage list(CurrentUser coach, String q, int page, int size) {
		WorkoutListQuery.Result result = query.find(coach.id(), q, page, size);
		var items = result.rows().stream()
			.map(r -> new WorkoutListItem(r.id(), r.name(), r.exerciseCount(), r.updatedAt()))
			.toList();
		int totalPages = (int) ((result.total() + size - 1) / size);
		return new WorkoutListPage(items, page, size, result.total(), totalPages);
	}

}
