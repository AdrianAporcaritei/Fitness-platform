package com.anafitlab.backend.workout.repository;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Collection;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import com.anafitlab.backend.workout.service.ExerciseLine;
import com.anafitlab.backend.workout.service.ExerciseLines;
import com.anafitlab.backend.workout.service.ExerciseLines.SetValues;

/** The exercise lines of workouts: planned values, or for a COMPLETED workout what was actually logged. */
@Repository
public class ExerciseLineQuery {

	private final NamedParameterJdbcTemplate jdbc;

	ExerciseLineQuery(NamedParameterJdbcTemplate jdbc) {
		this.jdbc = jdbc;
	}

	/**
	 * Per workout, its exercises in position order. A COMPLETED workout counts only its ticked sets with their actual
	 * values (an exercise with none is still listed, with 0 sets); any other counts all sets with planned values.
	 */
	public Map<UUID, List<ExerciseLine>> lines(Collection<UUID> workoutIds) {
		if (workoutIds.isEmpty()) {
			return Map.of();
		}
		Map<UUID, List<ExerciseLine>> result = new LinkedHashMap<>();
		Map<UUID, List<SetValues>> sets = new LinkedHashMap<>();
		Map<UUID, String> names = new LinkedHashMap<>();
		Map<UUID, UUID> owners = new LinkedHashMap<>();
		jdbc.query("SELECT we.workout_id, we.id AS we_id, e.name, w.status = 'COMPLETED' AS done,"
				+ " s.planned_reps, s.planned_weight_kg, s.actual_reps, s.actual_weight_kg, s.completed_at"
				+ " FROM workout_exercise we JOIN workout w ON w.id = we.workout_id"
				+ " JOIN exercise e ON e.id = we.exercise_id"
				+ " LEFT JOIN workout_set s ON s.workout_exercise_id = we.id"
				+ " WHERE we.workout_id IN (:ids) ORDER BY we.workout_id, we.position, s.set_number",
				new MapSqlParameterSource("ids", workoutIds), rs -> {
					UUID weId = rs.getObject("we_id", UUID.class);
					List<SetValues> list = sets.computeIfAbsent(weId, k -> new ArrayList<>());
					names.put(weId, rs.getString("name"));
					owners.put(weId, rs.getObject("workout_id", UUID.class));
					if (rs.getObject("planned_reps") == null) {
						return; // exercise without sets
					}
					if (rs.getBoolean("done")) {
						if (rs.getObject("completed_at") != null) {
							list.add(new SetValues(rs.getObject("actual_reps", Integer.class),
									rs.getObject("actual_weight_kg", BigDecimal.class)));
						}
					}
					else {
						list.add(new SetValues(rs.getObject("planned_reps", Integer.class),
								rs.getObject("planned_weight_kg", BigDecimal.class)));
					}
				});
		sets.forEach((weId, list) -> result.computeIfAbsent(owners.get(weId), k -> new ArrayList<>())
			.add(ExerciseLines.summarize(names.get(weId), list)));
		return result;
	}

}
