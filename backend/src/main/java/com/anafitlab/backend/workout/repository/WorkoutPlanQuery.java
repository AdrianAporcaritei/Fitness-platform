package com.anafitlab.backend.workout.repository;

import java.time.Instant;
import java.time.LocalDate;
import java.time.OffsetDateTime;
import java.util.List;
import java.util.UUID;

import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import com.anafitlab.backend.common.util.LikePatterns;
import com.anafitlab.backend.workout.entity.WorkoutStatus;

/** The workout plans a coach owns, and the workouts inside a plan, as flat rows. */
@Repository
public class WorkoutPlanQuery {

	private final NamedParameterJdbcTemplate jdbc;

	WorkoutPlanQuery(NamedParameterJdbcTemplate jdbc) {
		this.jdbc = jdbc;
	}

	public record Row(UUID id, String name, String description, int weeks, int workoutCount, Instant updatedAt) {
	}

	public record Result(List<Row> rows, long total) {
	}

	public record PlanWorkoutRow(UUID id, String name, int dayIndex, int exerciseCount, LocalDate scheduledDate,
			WorkoutStatus status) {
	}

	/** @param search null or blank for no search; otherwise a case-insensitive substring of the name */
	public Result list(UUID coachId, String search, int page, int size) {
		MapSqlParameterSource params = new MapSqlParameterSource("coachId", coachId);
		StringBuilder where = new StringBuilder(" WHERE p.coach_id = :coachId");
		if (search != null && !search.isBlank()) {
			where.append(" AND lower(p.name) LIKE :pattern ESCAPE '\\'");
			params.addValue("pattern", LikePatterns.contains(search));
		}
		String from = " FROM workout_plan p" + where;

		Long total = jdbc.queryForObject("SELECT count(*)" + from, params, Long.class);
		params.addValue("limit", size).addValue("offset", (long) page * size);
		List<Row> rows = jdbc.query(
				"SELECT p.id, p.name, p.description, p.weeks, p.updated_at,"
						+ " (SELECT count(*) FROM workout w WHERE w.workout_plan_id = p.id) AS workout_count"
						+ from + " ORDER BY p.updated_at DESC, p.id LIMIT :limit OFFSET :offset",
				params, (rs, n) -> new Row(rs.getObject("id", UUID.class), rs.getString("name"),
						rs.getString("description"), rs.getInt("weeks"), rs.getInt("workout_count"),
						rs.getObject("updated_at", OffsetDateTime.class).toInstant()));
		return new Result(rows, total == null ? 0 : total);
	}

	public List<PlanWorkoutRow> workouts(UUID planId) {
		return jdbc.query(
				"SELECT w.id, w.name, w.day_index, w.scheduled_date, w.status,"
						+ " (SELECT count(*) FROM workout_exercise we WHERE we.workout_id = w.id) AS exercise_count"
						+ " FROM workout w WHERE w.workout_plan_id = :planId ORDER BY w.day_index, w.created_at, w.id",
				new MapSqlParameterSource("planId", planId),
				(rs, n) -> new PlanWorkoutRow(rs.getObject("id", UUID.class), rs.getString("name"),
						rs.getInt("day_index"), rs.getInt("exercise_count"),
						rs.getObject("scheduled_date", LocalDate.class),
						WorkoutStatus.valueOf(rs.getString("status"))));
	}

}
