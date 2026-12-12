package com.anafitlab.backend.nutrition.repository;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDate;
import java.util.Collection;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

/** The days on which clients logged food, with the kcal eaten, for many clients in one statement. */
@Repository
public class LoggedDaysQuery {

	private final NamedParameterJdbcTemplate jdbc;

	LoggedDaysQuery(NamedParameterJdbcTemplate jdbc) {
		this.jdbc = jdbc;
	}

	/**
	 * Per client and date within the range, the kcal eaten: the non-removed items of ticked plan meals plus the diary
	 * entries, rounded HALF_UP to one decimal. A day appears only when a meal was ticked or an entry exists (a diary row
	 * with only notes does not count).
	 */
	public Map<UUID, Map<LocalDate, BigDecimal>> eatenKcal(Collection<UUID> clientIds, LocalDate from, LocalDate to) {
		Map<UUID, Map<LocalDate, BigDecimal>> result = new HashMap<>();
		if (clientIds.isEmpty()) {
			return result;
		}
		jdbc.query("""
				SELECT client_id, date, SUM(kcal) AS kcal FROM (
				    SELECT p.client_id, p.start_date + d.day_index AS date, COALESCE(SUM(i.kcal), 0.0) AS kcal
				    FROM meal m
				    JOIN meal_plan_day d ON d.id = m.meal_plan_day_id
				    JOIN meal_plan p ON p.id = d.meal_plan_id
				    LEFT JOIN meal_item i ON i.meal_id = m.id AND i.is_removed = false
				    WHERE p.client_id IN (:clientIds) AND m.eaten_at IS NOT NULL
				      AND p.start_date + d.day_index BETWEEN :from AND :to
				    GROUP BY p.client_id, p.start_date + d.day_index
				    UNION ALL
				    SELECT f.client_id, f.date, SUM(e.kcal) AS kcal
				    FROM food_diary f JOIN food_diary_entry e ON e.diary_id = f.id
				    WHERE f.client_id IN (:clientIds) AND f.date BETWEEN :from AND :to
				    GROUP BY f.client_id, f.date
				) logged
				GROUP BY client_id, date
				""", new MapSqlParameterSource("clientIds", clientIds).addValue("from", from).addValue("to", to),
				rs -> {
					result.computeIfAbsent(rs.getObject("client_id", UUID.class), k -> new HashMap<>())
						.put(rs.getObject("date", LocalDate.class),
								rs.getBigDecimal("kcal").setScale(1, RoundingMode.HALF_UP));
				});
		return result;
	}

}
