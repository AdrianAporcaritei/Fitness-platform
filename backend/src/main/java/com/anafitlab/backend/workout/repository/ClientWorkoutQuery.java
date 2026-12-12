package com.anafitlab.backend.workout.repository;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.Collection;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import com.anafitlab.backend.workout.dto.ClientWorkoutPage;
import com.anafitlab.backend.workout.dto.ClientWorkoutSummary;
import com.anafitlab.backend.workout.dto.LastTime;
import com.anafitlab.backend.workout.dto.LastTimeSet;
import com.anafitlab.backend.workout.entity.WorkoutStatus;
import com.anafitlab.backend.workout.service.WorkoutTransitions;
import com.anafitlab.backend.workout.util.BookingTimes;

/** The client's own dated workouts as list rows (never library, template or other clients' workouts). */
@Repository
public class ClientWorkoutQuery {

	private static final String SELECT = "SELECT w.client_id, w.id, w.name, w.scheduled_date, w.start_time, w.duration_minutes,"
			+ " w.status, p.name AS plan_name, w.perceived_exertion, f.rating,"
			+ " (SELECT count(*) FROM workout_exercise we WHERE we.workout_id = w.id) AS exercise_count,"
			+ " (SELECT count(*) FROM workout_set s JOIN workout_exercise we ON we.id = s.workout_exercise_id"
			+ "   WHERE we.workout_id = w.id) AS set_count,"
			+ " (SELECT count(*) FROM workout_set s JOIN workout_exercise we ON we.id = s.workout_exercise_id"
			+ "   WHERE we.workout_id = w.id AND s.completed_at IS NOT NULL) AS done_set_count"
			+ " FROM workout w"
			+ " LEFT JOIN workout_plan p ON p.id = w.workout_plan_id"
			+ " LEFT JOIN feedback f ON f.workout_id = w.id";

	private static final String OWN = " WHERE w.client_id = :clientId";

	private static final String BY_DAY = " ORDER BY w.scheduled_date, w.start_time NULLS LAST, w.created_at, w.id";

	private final NamedParameterJdbcTemplate jdbc;

	ClientWorkoutQuery(NamedParameterJdbcTemplate jdbc) {
		this.jdbc = jdbc;
	}

	/**
	 * The workout being done now with the client's current coach, whatever its date. An earlier coach's
	 * in-progress workout stays frozen and is not listed.
	 */
	public Optional<ClientWorkoutSummary> inProgress(UUID clientId, UUID coachId, LocalDate today) {
		return jdbc.query(SELECT + OWN + " AND w.coach_id = :coachId AND w.status = 'IN_PROGRESS'" + BY_DAY
				+ " LIMIT 1", new MapSqlParameterSource("clientId", clientId).addValue("coachId", coachId),
				mapper(today)).stream().findFirst();
	}

	/**
	 * The workouts dated that day, except the one in progress (it is listed on its own). With a coach, only that
	 * coach's workouts; with {@code coachId} null, all of the client's.
	 */
	public List<ClientWorkoutSummary> onDate(UUID clientId, UUID coachId, LocalDate date, LocalDate today) {
		return jdbc.query(SELECT + OWN + ofCoach(coachId) + " AND w.scheduled_date = :date"
				+ " AND w.status <> 'IN_PROGRESS'" + BY_DAY,
				new MapSqlParameterSource("clientId", clientId).addValue("coachId", coachId).addValue("date", date),
				mapper(today));
	}

	/**
	 * PLANNED workouts dated from {@code from} up to the day before {@code today}. With a coach, only that coach's
	 * workouts; with {@code coachId} null, all of the client's.
	 */
	public List<ClientWorkoutSummary> missed(UUID clientId, UUID coachId, LocalDate from, LocalDate today) {
		return jdbc.query(SELECT + OWN + ofCoach(coachId) + " AND w.status = 'PLANNED' AND w.scheduled_date >= :from"
				+ " AND w.scheduled_date < :today" + BY_DAY,
				new MapSqlParameterSource("clientId", clientId).addValue("coachId", coachId).addValue("from", from)
					.addValue("today", today),
				mapper(today));
	}

	/**
	 * Every workout dated from {@code from} to {@code to} inclusive, whatever its status (IN_PROGRESS included). With a
	 * coach, only that coach's; with {@code coachId} null, all of the client's.
	 */
	public List<ClientWorkoutSummary> between(UUID clientId, UUID coachId, LocalDate from, LocalDate to,
			LocalDate today) {
		return jdbc.query(SELECT + OWN + ofCoach(coachId) + " AND w.scheduled_date BETWEEN :from AND :to" + BY_DAY,
				new MapSqlParameterSource("clientId", clientId).addValue("coachId", coachId).addValue("from", from)
					.addValue("to", to),
				mapper(today));
	}

	/** The next PLANNED workout dated today or later. With a coach, only that coach's; null coach: any. */
	public Optional<ClientWorkoutSummary> firstPlannedFrom(UUID clientId, UUID coachId, LocalDate today) {
		return jdbc.query(SELECT + OWN + ofCoach(coachId) + " AND w.status = 'PLANNED' AND w.scheduled_date >= :today"
				+ BY_DAY + " LIMIT 1",
				new MapSqlParameterSource("clientId", clientId).addValue("coachId", coachId).addValue("today", today),
				mapper(today)).stream().findFirst();
	}

	/**
	 * This coach's workouts of the given clients dated from {@code from} to {@code to} inclusive, every status, in day
	 * order. Each summary's {@code missed} flag uses its own client's today.
	 */
	public List<ClientWorkoutRow> ofClients(Collection<UUID> clientIds, UUID coachId, LocalDate from, LocalDate to,
			Map<UUID, LocalDate> todayByClient) {
		if (clientIds.isEmpty()) {
			return List.of();
		}
		return jdbc.query(SELECT + " WHERE w.client_id IN (:clientIds) AND w.coach_id = :coachId"
				+ " AND w.scheduled_date BETWEEN :from AND :to" + BY_DAY,
				new MapSqlParameterSource("clientIds", clientIds).addValue("coachId", coachId)
					.addValue("from", from)
					.addValue("to", to),
				(rs, n) -> {
					UUID clientId = rs.getObject("client_id", UUID.class);
					return new ClientWorkoutRow(clientId, mapper(todayByClient.get(clientId)).mapRow(rs, n));
				});
	}

	private static String ofCoach(UUID coachId) {
		return coachId == null ? "" : " AND w.coach_id = :coachId";
	}

	/** PLANNED workouts dated after today. With a coach, only that coach's; with {@code coachId} null, all. */
	public ClientWorkoutPage upcoming(UUID clientId, UUID coachId, LocalDate today, int page, int size) {
		return page(clientId, coachId, today, page, size, " AND w.status = 'PLANNED' AND w.scheduled_date > :today", BY_DAY);
	}

	/** COMPLETED and SKIPPED workouts, newest first. With a coach, only that coach's; with {@code coachId} null, all. */
	public ClientWorkoutPage history(UUID clientId, UUID coachId, LocalDate today, int page, int size) {
		return page(clientId, coachId, today, page, size, " AND w.status IN ('COMPLETED', 'SKIPPED')",
				" ORDER BY coalesce(w.completed_at, w.updated_at) DESC, w.scheduled_date DESC, w.id");
	}

	private ClientWorkoutPage page(UUID clientId, UUID coachId, LocalDate today, int page, int size, String filter,
			String order) {
		filter = ofCoach(coachId) + filter;
		MapSqlParameterSource params = new MapSqlParameterSource("clientId", clientId).addValue("coachId", coachId)
			.addValue("today", today);
		Long total = jdbc.queryForObject("SELECT count(*) FROM workout w" + OWN + filter, params, Long.class);
		params.addValue("limit", size).addValue("offset", (long) page * size);
		List<ClientWorkoutSummary> items = jdbc.query(SELECT + OWN + filter + order + " LIMIT :limit OFFSET :offset",
				params, mapper(today));
		long count = total == null ? 0 : total;
		return new ClientWorkoutPage(items, page, size, count, (int) ((count + size - 1) / size));
	}

	/**
	 * For each given exercise, the ticked sets of the client's most recent COMPLETED workout (other than the
	 * excluded one) in which a set of it was ticked, in set order. Exercises never done are absent.
	 */
	public Map<UUID, LastTime> lastTime(UUID clientId, UUID excludeWorkoutId, Collection<UUID> exerciseIds) {
		if (exerciseIds.isEmpty()) {
			return Map.of();
		}
		MapSqlParameterSource params = new MapSqlParameterSource("clientId", clientId)
			.addValue("exclude", excludeWorkoutId).addValue("ids", exerciseIds);
		Map<UUID, List<LastTimeSet>> sets = new LinkedHashMap<>();
		Map<UUID, LocalDate> dates = new LinkedHashMap<>();
		jdbc.query("WITH latest AS ("
				+ " SELECT DISTINCT ON (we.exercise_id) we.exercise_id, we.id AS we_id, w.scheduled_date"
				+ " FROM workout_exercise we JOIN workout w ON w.id = we.workout_id"
				+ " WHERE w.client_id = :clientId AND w.status = 'COMPLETED' AND w.id <> :exclude"
				+ " AND we.exercise_id IN (:ids)"
				+ " AND EXISTS (SELECT 1 FROM workout_set s WHERE s.workout_exercise_id = we.id"
				+ "   AND s.completed_at IS NOT NULL)"
				+ " ORDER BY we.exercise_id, w.completed_at DESC, w.id, we.position)"
				+ " SELECT l.exercise_id, l.scheduled_date, s.actual_reps, s.actual_weight_kg, s.actual_rpe"
				+ " FROM latest l JOIN workout_set s ON s.workout_exercise_id = l.we_id AND s.completed_at IS NOT NULL"
				+ " ORDER BY l.exercise_id, s.set_number", params, rs -> {
					UUID exerciseId = rs.getObject("exercise_id", UUID.class);
					dates.put(exerciseId, rs.getObject("scheduled_date", LocalDate.class));
					sets.computeIfAbsent(exerciseId, k -> new ArrayList<>())
						.add(new LastTimeSet(rs.getInt("actual_reps"), rs.getObject("actual_weight_kg", BigDecimal.class),
								rs.getObject("actual_rpe", BigDecimal.class)));
				});
		Map<UUID, LastTime> result = new LinkedHashMap<>();
		sets.forEach((exerciseId, list) -> result.put(exerciseId, new LastTime(dates.get(exerciseId), list)));
		return result;
	}

	private static RowMapper<ClientWorkoutSummary> mapper(LocalDate today) {
		return (rs, n) -> {
			WorkoutStatus status = WorkoutStatus.valueOf(rs.getString("status"));
			LocalDate date = rs.getObject("scheduled_date", LocalDate.class);
			return new ClientWorkoutSummary(rs.getObject("id", UUID.class), rs.getString("name"), date,
					BookingTimes.format(rs.getObject("start_time", LocalTime.class)),
					rs.getObject("duration_minutes", Integer.class), status,
					WorkoutTransitions.missed(status, date, today), rs.getString("plan_name"),
					rs.getInt("exercise_count"), rs.getInt("set_count"), rs.getInt("done_set_count"),
					rs.getObject("perceived_exertion", Integer.class), rs.getObject("rating", Integer.class));
		};
	}

}
