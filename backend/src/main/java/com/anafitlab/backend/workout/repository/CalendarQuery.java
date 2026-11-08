package com.anafitlab.backend.workout.repository;

import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;
import java.util.UUID;

import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.workout.dto.CalendarEntry;
import com.anafitlab.backend.workout.entity.WorkoutStatus;
import com.anafitlab.backend.workout.util.BookingTimes;

/** The workouts (bookings and client-plan workouts) of a coach's current (active or paused) clients in a date range. */
@Repository
public class CalendarQuery {

	private final NamedParameterJdbcTemplate jdbc;

	CalendarQuery(NamedParameterJdbcTemplate jdbc) {
		this.jdbc = jdbc;
	}

	/** @param clientId null for all of the coach's clients */
	public List<CalendarEntry> find(UUID coachId, LocalDate from, LocalDate to, UUID clientId) {
		MapSqlParameterSource params = new MapSqlParameterSource("coachId", coachId).addValue("from", from)
			.addValue("to", to);
		String clientFilter = "";
		if (clientId != null) {
			clientFilter = " AND w.client_id = :clientId";
			params.addValue("clientId", clientId);
		}
		return jdbc.query("SELECT w.id, w.scheduled_date, w.name, w.status, u.id AS client_id, u.first_name,"
				+ " u.last_name, cc.status AS rel, w.start_time, w.duration_minutes,"
				+ " p.id AS plan_id, p.name AS plan_name, w.day_index, f.rating"
				+ " FROM workout w"
				+ " JOIN coach_client cc ON cc.client_id = w.client_id AND cc.coach_id = :coachId"
				+ " AND cc.status IN ('ACTIVE', 'PAUSED')"
				+ " JOIN app_user u ON u.id = w.client_id"
				+ " LEFT JOIN workout_plan p ON p.id = w.workout_plan_id"
				+ " LEFT JOIN feedback f ON f.workout_id = w.id"
				+ " WHERE w.coach_id = :coachId AND w.client_id IS NOT NULL"
				+ " AND w.scheduled_date BETWEEN :from AND :to" + clientFilter
				+ " ORDER BY w.scheduled_date, w.start_time NULLS FIRST, lower(u.last_name), lower(u.first_name), lower(w.name), w.id",
				params,
				(rs, n) -> new CalendarEntry(rs.getObject("id", UUID.class),
						rs.getObject("scheduled_date", LocalDate.class), rs.getString("name"),
						rs.getObject("client_id", UUID.class), rs.getString("first_name"),
						rs.getString("last_name"), WorkoutStatus.valueOf(rs.getString("status")),
						RelationshipStatus.valueOf(rs.getString("rel")),
						BookingTimes.format(rs.getObject("start_time", LocalTime.class)),
						rs.getObject("duration_minutes", Integer.class), rs.getObject("plan_id", UUID.class),
						rs.getString("plan_name"), rs.getObject("day_index", Integer.class), false,
						rs.getObject("rating", Integer.class)));
	}

}
