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
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.workout.dto.WorkoutPlanKind;
import com.anafitlab.backend.workout.entity.WorkoutPlanStatus;
import com.anafitlab.backend.workout.entity.WorkoutStatus;

/** The workout plans a coach owns, and the workouts inside a plan, as flat rows. */
@Repository
public class WorkoutPlanQuery {

	private final NamedParameterJdbcTemplate jdbc;

	WorkoutPlanQuery(NamedParameterJdbcTemplate jdbc) {
		this.jdbc = jdbc;
	}

	public record Row(UUID id, String name, String description, int weeks, int workoutCount, Instant updatedAt,
			UUID clientId, String clientFirstName, String clientLastName, LocalDate startDate,
			WorkoutPlanStatus status, UUID sourceTemplateId, RelationshipStatus relationshipStatus) {
	}

	public record Result(List<Row> rows, long total) {
	}

	public record PlanWorkoutRow(UUID id, String name, int dayIndex, int exerciseCount, LocalDate scheduledDate,
			WorkoutStatus status, UUID clientId, Integer rating) {
	}

	/**
	 * @param kind TEMPLATE (client_id null) or CLIENT (plans of the coach's ACTIVE or PAUSED clients)
	 * @param clientId only for CLIENT: restrict to one client; ignored for TEMPLATE
	 * @param search null or blank for no search; otherwise a case-insensitive substring of the name
	 */
	public Result list(UUID coachId, WorkoutPlanKind kind, UUID clientId, String search, int page, int size) {
		MapSqlParameterSource params = new MapSqlParameterSource("coachId", coachId);
		boolean client = kind == WorkoutPlanKind.CLIENT;
		StringBuilder from = new StringBuilder(" FROM workout_plan p");
		StringBuilder where = new StringBuilder(" WHERE p.coach_id = :coachId");
		if (client) {
			from.append(" JOIN coach_client cc ON cc.client_id = p.client_id AND cc.coach_id = :coachId"
					+ " AND cc.status IN ('ACTIVE','PAUSED') JOIN app_user u ON u.id = p.client_id");
			if (clientId != null) {
				where.append(" AND p.client_id = :clientId");
				params.addValue("clientId", clientId);
			}
		}
		else {
			where.append(" AND p.client_id IS NULL");
		}
		if (search != null && !search.isBlank()) {
			where.append(" AND lower(p.name) LIKE :pattern ESCAPE '\\'");
			params.addValue("pattern", LikePatterns.contains(search));
		}
		from.append(where);

		Long total = jdbc.queryForObject("SELECT count(*)" + from, params, Long.class);
		params.addValue("limit", size).addValue("offset", (long) page * size);
		String columns = client
				? ", p.client_id, u.first_name, u.last_name, p.start_date, p.status, p.source_template_id,"
						+ " cc.status AS relationship_status"
				: "";
		String order = client ? " ORDER BY p.start_date DESC, lower(p.name), p.id"
				: " ORDER BY p.updated_at DESC, p.id";
		List<Row> rows = jdbc.query(
				"SELECT p.id, p.name, p.description, p.weeks, p.updated_at,"
						+ " (SELECT count(*) FROM workout w WHERE w.workout_plan_id = p.id) AS workout_count"
						+ columns + from + order + " LIMIT :limit OFFSET :offset",
				params, (rs, n) -> new Row(rs.getObject("id", UUID.class), rs.getString("name"),
						rs.getString("description"), rs.getInt("weeks"), rs.getInt("workout_count"),
						rs.getObject("updated_at", OffsetDateTime.class).toInstant(),
						client ? rs.getObject("client_id", UUID.class) : null,
						client ? rs.getString("first_name") : null, client ? rs.getString("last_name") : null,
						client ? rs.getObject("start_date", LocalDate.class) : null,
						client ? WorkoutPlanStatus.valueOf(rs.getString("status")) : null,
						client ? rs.getObject("source_template_id", UUID.class) : null,
						client ? RelationshipStatus.valueOf(rs.getString("relationship_status")) : null));
		return new Result(rows, total == null ? 0 : total);
	}

	public List<PlanWorkoutRow> workouts(UUID planId) {
		return jdbc.query(
				"SELECT w.id, w.name, w.day_index, w.scheduled_date, w.status, w.client_id, f.rating,"
						+ " (SELECT count(*) FROM workout_exercise we WHERE we.workout_id = w.id) AS exercise_count"
						+ " FROM workout w LEFT JOIN feedback f ON f.workout_id = w.id WHERE w.workout_plan_id = :planId ORDER BY w.day_index, w.created_at, w.id",
				new MapSqlParameterSource("planId", planId),
				(rs, n) -> new PlanWorkoutRow(rs.getObject("id", UUID.class), rs.getString("name"),
						rs.getInt("day_index"), rs.getInt("exercise_count"),
						rs.getObject("scheduled_date", LocalDate.class),
						WorkoutStatus.valueOf(rs.getString("status")), rs.getObject("client_id", UUID.class),
						rs.getObject("rating", Integer.class)));
	}

}
