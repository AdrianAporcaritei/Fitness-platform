package com.anafitlab.backend.nutrition.repository;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;
import java.util.Set;
import java.util.UUID;

import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import com.anafitlab.backend.common.util.LikePatterns;

/** Live (not deleted) foods of a set of owners. */
@Repository
public class FoodListQuery {

	private final NamedParameterJdbcTemplate jdbc;

	FoodListQuery(NamedParameterJdbcTemplate jdbc) {
		this.jdbc = jdbc;
	}

	public record Row(UUID id, String name, BigDecimal kcal100g, BigDecimal protein100g, BigDecimal carbs100g,
			BigDecimal fat100g, BigDecimal fibre100g, String portionName, BigDecimal portionG, UUID ownerId,
			Instant createdAt, Instant updatedAt) {
	}

	public record Result(List<Row> rows, long total) {
	}

	/**
	 * @param search null or blank for no search; otherwise a case-insensitive substring of the name. With a
	 *        search the order is name then id, without it newest first.
	 */
	public Result find(Set<UUID> ownerIds, String search, int page, int size) {
		MapSqlParameterSource params = new MapSqlParameterSource("ownerIds", ownerIds);
		StringBuilder where = new StringBuilder(" WHERE owner_id IN (:ownerIds) AND deleted_at IS NULL");
		boolean searching = search != null && !search.isBlank();
		if (searching) {
			where.append(" AND lower(name) LIKE :pattern ESCAPE '\\'");
			params.addValue("pattern", LikePatterns.contains(search));
		}
		String from = " FROM food" + where;

		Long total = jdbc.queryForObject("SELECT count(*)" + from, params, Long.class);
		params.addValue("limit", size).addValue("offset", (long) page * size);
		String order = searching ? " ORDER BY lower(name), id" : " ORDER BY created_at DESC, id";
		List<Row> rows = jdbc.query(
				"SELECT id, name, kcal_100g, protein_100g, carbs_100g, fat_100g, fibre_100g, portion_name, portion_g, owner_id, created_at, updated_at"
						+ from + order + " LIMIT :limit OFFSET :offset",
				params, (rs, n) -> new Row(rs.getObject("id", UUID.class), rs.getString("name"),
						rs.getBigDecimal("kcal_100g"), rs.getBigDecimal("protein_100g"),
						rs.getBigDecimal("carbs_100g"), rs.getBigDecimal("fat_100g"),
						rs.getBigDecimal("fibre_100g"), rs.getString("portion_name"), rs.getBigDecimal("portion_g"),
						rs.getObject("owner_id", UUID.class), rs.getTimestamp("created_at").toInstant(),
						rs.getTimestamp("updated_at").toInstant()));
		return new Result(rows, total == null ? 0 : total);
	}

}
