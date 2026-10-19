package com.anafitlab.backend.workout.service;

import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.workout.dto.ExerciseListItem;
import com.anafitlab.backend.workout.dto.ExerciseListPage;
import com.anafitlab.backend.workout.dto.ExerciseListScope;
import com.anafitlab.backend.workout.dto.ExerciseScope;
import com.anafitlab.backend.workout.entity.Equipment;
import com.anafitlab.backend.workout.entity.MuscleGroup;
import com.anafitlab.backend.workout.repository.ExerciseListQuery;

@Service
public class ExerciseListService {

	private final ExerciseListQuery query;

	ExerciseListService(ExerciseListQuery query) {
		this.query = query;
	}

	/** The global exercises and the coach's own, filtered and paginated; see {@link ExerciseListQuery}. */
	@Transactional(readOnly = true)
	public ExerciseListPage list(CurrentUser coach, String q, MuscleGroup muscle, Equipment equipment,
			ExerciseListScope scope, int page, int size) {
		ExerciseListQuery.Result result = query.find(coach.id(), q, muscle, equipment, scope, page, size);
		var items = result.rows().stream()
			.map(r -> new ExerciseListItem(r.id(), r.name(), r.primaryMuscleGroup(), r.secondaryMuscleGroups(),
					r.equipment(), r.global() ? ExerciseScope.GLOBAL : ExerciseScope.MINE))
			.toList();
		int totalPages = (int) ((result.total() + size - 1) / size);
		return new ExerciseListPage(items, page, size, result.total(), totalPages);
	}

}
