package com.anafitlab.backend.nutrition.repository;

import java.time.LocalDate;
import java.util.Collection;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import com.anafitlab.backend.nutrition.service.Nutrients;

/** Day totals of client plans in one statement. */
@Repository
public class ClientMealDayQuery {

	private final NamedParameterJdbcTemplate jdbc;

	ClientMealDayQuery(NamedParameterJdbcTemplate jdbc) {
		this.jdbc = jdbc;
	}

	/**
	 * The totals of every existing day of the plans, by plan id and day index: the sum of the stored values of the
	 * items that are not removed, 0.0 for an empty day.
	 */
	public Map<UUID, Map<Integer, Nutrients>> totals(Collection<UUID> planIds) {
		Map<UUID, Map<Integer, Nutrients>> result = new HashMap<>();
		if (planIds.isEmpty()) {
			return result;
		}
		jdbc.query("""
				SELECT d.meal_plan_id, d.day_index,
				       COALESCE(SUM(i.kcal), 0.0) AS kcal, COALESCE(SUM(i.protein_g), 0.0) AS protein,
				       COALESCE(SUM(i.carbs_g), 0.0) AS carbs, COALESCE(SUM(i.fat_g), 0.0) AS fat,
				       COALESCE(SUM(i.fibre_g), 0.0) AS fibre
				FROM meal_plan_day d
				LEFT JOIN meal m ON m.meal_plan_day_id = d.id
				LEFT JOIN meal_item i ON i.meal_id = m.id AND i.is_removed = false
				WHERE d.meal_plan_id IN (:planIds)
				GROUP BY d.meal_plan_id, d.day_index
				""", new MapSqlParameterSource("planIds", planIds), rs -> {
			result.computeIfAbsent(rs.getObject("meal_plan_id", UUID.class), k -> new HashMap<>())
				.put(rs.getInt("day_index"), new Nutrients(rs.getBigDecimal("kcal"), rs.getBigDecimal("protein"),
						rs.getBigDecimal("carbs"), rs.getBigDecimal("fat"), rs.getBigDecimal("fibre")));
		});
		return result;
	}

	/**
	 * The totals of the ticked meals of the plans by date (plan start plus day index), within the range: the sum of
	 * the items that are not removed, zero for a ticked meal without items. Dates without a ticked meal are absent.
	 */
	public Map<LocalDate, Nutrients> tickedTotals(Collection<UUID> planIds, LocalDate from, LocalDate to) {
		if (planIds.isEmpty()) {
			return new HashMap<>();
		}
		return tickedTotals("p.id IN (:owner)", planIds, from, to);
	}

	/** Like {@link #tickedTotals(Collection, LocalDate, LocalDate)} over every plan of the client, whoever assigned it. */
	public Map<LocalDate, Nutrients> tickedTotalsOfClient(UUID clientId, LocalDate from, LocalDate to) {
		return tickedTotals("p.client_id = :owner", clientId, from, to);
	}

	private Map<LocalDate, Nutrients> tickedTotals(String planFilter, Object owner, LocalDate from, LocalDate to) {
		Map<LocalDate, Nutrients> result = new HashMap<>();
		jdbc.query("""
				SELECT p.start_date + d.day_index AS date,
				       COALESCE(SUM(i.kcal), 0.0) AS kcal, COALESCE(SUM(i.protein_g), 0.0) AS protein,
				       COALESCE(SUM(i.carbs_g), 0.0) AS carbs, COALESCE(SUM(i.fat_g), 0.0) AS fat,
				       COALESCE(SUM(i.fibre_g), 0.0) AS fibre
				FROM meal m
				JOIN meal_plan_day d ON d.id = m.meal_plan_day_id
				JOIN meal_plan p ON p.id = d.meal_plan_id
				LEFT JOIN meal_item i ON i.meal_id = m.id AND i.is_removed = false
				WHERE %s AND m.eaten_at IS NOT NULL
				  AND p.start_date + d.day_index BETWEEN :from AND :to
				GROUP BY p.start_date + d.day_index
				""".formatted(planFilter), new MapSqlParameterSource("owner", owner).addValue("from", from).addValue("to", to), rs -> {
			result.put(rs.getObject("date", LocalDate.class), new Nutrients(rs.getBigDecimal("kcal"),
					rs.getBigDecimal("protein"), rs.getBigDecimal("carbs"), rs.getBigDecimal("fat"),
					rs.getBigDecimal("fibre")));
		});
		return result;
	}

}
