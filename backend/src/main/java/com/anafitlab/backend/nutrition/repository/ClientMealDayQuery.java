package com.anafitlab.backend.nutrition.repository;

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

}
