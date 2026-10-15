package com.anafitlab.backend.workout.repository;

import java.util.Arrays;
import java.util.List;
import java.util.UUID;

import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import com.anafitlab.backend.common.util.LikePatterns;
import com.anafitlab.backend.workout.dto.ExerciseListScope;
import com.anafitlab.backend.workout.entity.Equipment;
import com.anafitlab.backend.workout.entity.MuscleGroup;

/** The exercise library a coach sees: global exercises and the coach's own, never deleted ones. */
@Repository
public class ExerciseListQuery {

	private final NamedParameterJdbcTemplate jdbc;

	ExerciseListQuery(NamedParameterJdbcTemplate jdbc) {
		this.jdbc = jdbc;
	}

	public record Row(UUID id, String name, MuscleGroup primaryMuscleGroup, List<MuscleGroup> secondaryMuscleGroups,
			Equipment equipment, boolean global) {
	}

	public record Result(List<Row> rows, long total) {
	}

	/**
	 * @param search null or blank for no search; otherwise a case-insensitive substring of the name
	 * @param muscle null for any; otherwise matched against the primary or a secondary muscle group
	 * @param equipment null for any
	 */
	public Result find(UUID coachId, String search, MuscleGroup muscle, Equipment equipment, ExerciseListScope scope,
			int page, int size) {
		MapSqlParameterSource params = new MapSqlParameterSource("coachId", coachId);
		StringBuilder where = new StringBuilder(" WHERE deleted_at IS NULL AND ");
		where.append(switch (scope) {
			case ALL -> "(owner_id IS NULL OR owner_id = :coachId)";
			case GLOBAL -> "owner_id IS NULL";
			case MINE -> "owner_id = :coachId";
		});
		if (search != null && !search.isBlank()) {
			where.append(" AND lower(name) LIKE :pattern ESCAPE '\\'");
			params.addValue("pattern", LikePatterns.contains(search));
		}
		if (muscle != null) {
			where.append(" AND (primary_muscle_group = :muscle OR :muscle = ANY(secondary_muscle_groups))");
			params.addValue("muscle", muscle.name());
		}
		if (equipment != null) {
			where.append(" AND equipment = :equipment");
			params.addValue("equipment", equipment.name());
		}
		String from = " FROM exercise" + where;

		Long total = jdbc.queryForObject("SELECT count(*)" + from, params, Long.class);
		params.addValue("limit", size).addValue("offset", (long) page * size);
		List<Row> rows = jdbc.query(
				"SELECT id, name, primary_muscle_group, secondary_muscle_groups, equipment, owner_id" + from
						+ " ORDER BY lower(name), id LIMIT :limit OFFSET :offset",
				params, (rs, n) -> {
					String[] secondary = (String[]) rs.getArray("secondary_muscle_groups").getArray();
					String equipmentName = rs.getString("equipment");
					return new Row(rs.getObject("id", UUID.class), rs.getString("name"),
							MuscleGroup.valueOf(rs.getString("primary_muscle_group")),
							Arrays.stream(secondary).map(MuscleGroup::valueOf).toList(),
							equipmentName == null ? null : Equipment.valueOf(equipmentName),
							rs.getObject("owner_id") == null);
				});
		return new Result(rows, total == null ? 0 : total);
	}

}
