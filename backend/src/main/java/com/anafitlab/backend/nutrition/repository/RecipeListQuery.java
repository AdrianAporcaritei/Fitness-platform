package com.anafitlab.backend.nutrition.repository;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

import org.springframework.jdbc.core.RowMapper;
import org.springframework.jdbc.core.namedparam.MapSqlParameterSource;
import org.springframework.jdbc.core.namedparam.NamedParameterJdbcTemplate;
import org.springframework.stereotype.Repository;

import com.anafitlab.backend.common.util.LikePatterns;
import com.anafitlab.backend.nutrition.entity.RecipeVisibility;

/** Live (not deleted) recipes of one owner. */
@Repository
public class RecipeListQuery {

	private final NamedParameterJdbcTemplate jdbc;

	RecipeListQuery(NamedParameterJdbcTemplate jdbc) {
		this.jdbc = jdbc;
	}

	public record Row(UUID id, String title, int servings, RecipeVisibility visibility, BigDecimal kcal,
			BigDecimal proteinG, BigDecimal carbsG, BigDecimal fatG, BigDecimal fibreG, Instant updatedAt) {
	}

	public record Result(List<Row> rows, long total) {
	}

	/**
	 * @param sharedOnly only SHARED_WITH_CLIENTS recipes (what a client sees)
	 * @param search null or blank for none; otherwise a case- and diacritic-insensitive substring of the title.
	 *        With a search the order is title then id; without it newest update first.
	 */
	public Result find(UUID ownerId, boolean sharedOnly, String search, int page, int size) {
		MapSqlParameterSource params = new MapSqlParameterSource("owner", ownerId);
		StringBuilder from = new StringBuilder(" FROM recipe r WHERE r.owner_id = :owner AND r.deleted_at IS NULL");
		if (sharedOnly) {
			from.append(" AND r.visibility = 'SHARED_WITH_CLIENTS'");
		}
		boolean searching = search != null && !search.isBlank();
		if (searching) {
			from.append(" AND ").append(DiacriticFolding.sql("r.title")).append(" LIKE :pattern ESCAPE '\\'");
			params.addValue("pattern", LikePatterns.contains(DiacriticFolding.fold(search)));
		}
		Long total = jdbc.queryForObject("SELECT count(*)" + from, params, Long.class);
		params.addValue("limit", size).addValue("offset", (long) page * size);
		String order = searching ? " ORDER BY lower(r.title), r.id" : " ORDER BY r.updated_at DESC, r.id";
		List<Row> rows = jdbc.query("SELECT r.id, r.title, r.servings, r.visibility, r.kcal, r.protein_g, r.carbs_g,"
				+ " r.fat_g, r.fibre_g, r.updated_at" + from + order + " LIMIT :limit OFFSET :offset", params, ROW);
		return new Result(rows, total == null ? 0 : total);
	}

	private static final RowMapper<Row> ROW = (rs, n) -> new Row(rs.getObject("id", UUID.class),
			rs.getString("title"), rs.getInt("servings"), RecipeVisibility.valueOf(rs.getString("visibility")),
			rs.getBigDecimal("kcal"), rs.getBigDecimal("protein_g"), rs.getBigDecimal("carbs_g"),
			rs.getBigDecimal("fat_g"), rs.getBigDecimal("fibre_g"), rs.getTimestamp("updated_at").toInstant());

}
