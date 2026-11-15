package com.anafitlab.backend.nutrition.repository;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import com.anafitlab.backend.common.util.LikePatterns;

/** A coach's meal-plan templates (client copies are not listed). */
@Repository
public class MealPlanListQuery {

	private final NamedParameterJdbcTemplate jdbc;

	MealPlanListQuery(NamedParameterJdbcTemplate jdbc) {
		this.jdbc = jdbc;
	}

	public record Row(UUID id, String name, String description, int cycleDays, Instant updatedAt) {
	}

	public record Result(List<Row> rows, long total) {
	}

	/**
	 * @param search null or blank for none; otherwise a case- and diacritic-insensitive substring of the name.
	 *        With a search the order is name then id; without it newest update first.
	 */
	public Result find(UUID coachId, String search, int page, int size) {
		MapSqlParameterSource params = new MapSqlParameterSource("coach", coachId);
		StringBuilder from = new StringBuilder(" FROM meal_plan p WHERE p.coach_id = :coach AND p.client_id IS NULL");
		boolean searching = search != null && !search.isBlank();
		if (searching) {
			from.append(" AND ").append(DiacriticFolding.sql("p.name")).append(" LIKE :pattern ESCAPE '\\'");
			params.addValue("pattern", LikePatterns.contains(DiacriticFolding.fold(search)));
		}
		Long total = jdbc.queryForObject("SELECT count(*)" + from, params, Long.class);
		params.addValue("limit", size).addValue("offset", (long) page * size);
		String order = searching ? " ORDER BY lower(p.name), p.id" : " ORDER BY p.updated_at DESC, p.id";
		List<Row> rows = jdbc.query("SELECT p.id, p.name, p.description, p.cycle_days, p.updated_at" + from + order
				+ " LIMIT :limit OFFSET :offset", params, ROW);
		return new Result(rows, total == null ? 0 : total);
	}

	private static final RowMapper<Row> ROW = (rs, n) -> new Row(rs.getObject("id", UUID.class), rs.getString("name"),
			rs.getString("description"), rs.getInt("cycle_days"), rs.getTimestamp("updated_at").toInstant());

}
