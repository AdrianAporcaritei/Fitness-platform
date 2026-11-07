package com.anafitlab.backend.workout.repository;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import com.anafitlab.backend.common.util.LikePatterns;

/** The workouts a coach owns, with their exercise counts. */
@Repository
public class WorkoutListQuery {

	private final NamedParameterJdbcTemplate jdbc;

	WorkoutListQuery(NamedParameterJdbcTemplate jdbc) {
		this.jdbc = jdbc;
	}

	public record Row(UUID id, String name, int exerciseCount, Instant updatedAt) {
	}

	public record Result(List<Row> rows, long total) {
	}

	/** @param search null or blank for no search; otherwise a case-insensitive substring of the name */
	public Result find(UUID coachId, String search, int page, int size) {
		MapSqlParameterSource params = new MapSqlParameterSource("coachId", coachId);
		StringBuilder where = new StringBuilder(" WHERE w.coach_id = :coachId AND w.client_id IS NULL AND w.workout_plan_id IS NULL");
		if (search != null && !search.isBlank()) {
			where.append(" AND lower(w.name) LIKE :pattern ESCAPE '\\'");
			params.addValue("pattern", LikePatterns.contains(search));
		}
		String from = " FROM workout w" + where;

		Long total = jdbc.queryForObject("SELECT count(*)" + from, params, Long.class);
		params.addValue("limit", size).addValue("offset", (long) page * size);
		List<Row> rows = jdbc.query(
				"SELECT w.id, w.name, w.updated_at,"
						+ " (SELECT count(*) FROM workout_exercise we WHERE we.workout_id = w.id) AS exercise_count"
						+ from + " ORDER BY lower(w.name), w.id LIMIT :limit OFFSET :offset",
				params, (rs, n) -> new Row(rs.getObject("id", UUID.class), rs.getString("name"),
						rs.getInt("exercise_count"), rs.getObject("updated_at", java.time.OffsetDateTime.class).toInstant()));
		return new Result(rows, total == null ? 0 : total);
	}

}
