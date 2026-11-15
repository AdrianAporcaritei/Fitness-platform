package com.anafitlab.backend.nutrition.repository;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.ArrayList;
import java.util.Collection;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

import org.springframework.jdbc.core.RowMapper;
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

	private static final String COLUMNS = "SELECT f.id, COALESCE(t.name, f.name) AS name, f.kcal_100g, f.protein_100g, f.carbs_100g, f.fat_100g, f.fibre_100g,"
			+ " COALESCE(t.portion_name, f.portion_name) AS portion_name, f.portion_g, f.owner_id, f.created_at, f.updated_at";

	private static final String FROM = " FROM food f LEFT JOIN food_translation t ON t.food_id = f.id AND t.locale = :language";

	private static final String LIBRARY = "(f.owner_id IS NULL AND f.source = 'SYSTEM')";

	/**
	 * @param includeLibrary whether the built-in (SYSTEM) foods are listed next to the owners' foods
	 * @param language the caller's language: names come from the matching translation, else the base name
	 * @param search null or blank for no search; otherwise a case-insensitive substring of the base or the
	 *        Romanian name. With a search the order is display name then id; without it the owners' foods come
	 *        first, newest first, then the library by display name.
	 */
	public Result find(Set<UUID> ownerIds, boolean includeLibrary, String language, String search, int page,
			int size) {
		MapSqlParameterSource params = new MapSqlParameterSource("language", language);
		List<String> sources = new ArrayList<>();
		if (!ownerIds.isEmpty()) {
			sources.add("f.owner_id IN (:ownerIds)");
			params.addValue("ownerIds", ownerIds);
		}
		if (includeLibrary) {
			sources.add(LIBRARY);
		}
		if (sources.isEmpty()) {
			return new Result(List.of(), 0);
		}
		StringBuilder where = new StringBuilder(" WHERE (" + String.join(" OR ", sources) + ") AND f.deleted_at IS NULL");
		boolean searching = search != null && !search.isBlank();
		if (searching) {
			where.append(" AND (" + DiacriticFolding.sql("f.name") + " LIKE :pattern ESCAPE '\\'"
					+ " OR EXISTS (SELECT 1 FROM food_translation x WHERE x.food_id = f.id AND " + DiacriticFolding.sql("x.name") + " LIKE :pattern ESCAPE '\\'))");
			params.addValue("pattern", LikePatterns.contains(DiacriticFolding.fold(search)));
		}
		String from = FROM + where;

		Long total = jdbc.queryForObject("SELECT count(*)" + from, params, Long.class);
		params.addValue("limit", size).addValue("offset", (long) page * size);
		String order = searching ? " ORDER BY lower(COALESCE(t.name, f.name)), f.id"
				: " ORDER BY (f.owner_id IS NULL), CASE WHEN f.owner_id IS NULL THEN NULL ELSE f.created_at END DESC NULLS LAST,"
						+ " lower(COALESCE(t.name, f.name)), f.id";
		List<Row> rows = jdbc.query(COLUMNS + from + order + " LIMIT :limit OFFSET :offset", params, ROW);
		return new Result(rows, total == null ? 0 : total);
	}

	/** A food as a recipe ingredient shows it: localized names, whose it is, and whether it was deleted. */
	public record FoodRef(UUID id, String name, String portionName, BigDecimal portionG, UUID ownerId,
			boolean library, boolean deleted) {
	}

	/** Every given id that exists, deleted ones included, with names in the given language. */
	public Map<UUID, FoodRef> findRefs(Collection<UUID> ids, String language) {
		Map<UUID, FoodRef> refs = new HashMap<>();
		if (ids.isEmpty()) {
			return refs;
		}
		jdbc.query("SELECT f.id, COALESCE(t.name, f.name) AS name, COALESCE(t.portion_name, f.portion_name) AS portion_name,"
				+ " f.portion_g, f.owner_id, " + LIBRARY + " AS library, (f.deleted_at IS NOT NULL) AS deleted" + FROM
				+ " WHERE f.id IN (:ids)", new MapSqlParameterSource("ids", ids).addValue("language", language), rs -> {
					UUID id = rs.getObject("id", UUID.class);
					refs.put(id,
							new FoodRef(id, rs.getString("name"), rs.getString("portion_name"),
									rs.getBigDecimal("portion_g"), rs.getObject("owner_id", UUID.class),
									rs.getBoolean("library"), rs.getBoolean("deleted")));
				});
		return refs;
	}

	/** A built-in food with its name and portion name in the given language. */
	public Optional<Row> findLibraryFood(UUID id, String language) {
		return jdbc
			.query(COLUMNS + FROM + " WHERE f.id = :id AND " + LIBRARY + " AND f.deleted_at IS NULL",
					new MapSqlParameterSource("id", id).addValue("language", language), ROW)
			.stream()
			.findFirst();
	}

	private static final RowMapper<Row> ROW = (rs, n) -> new Row(rs.getObject("id", UUID.class),
			rs.getString("name"), rs.getBigDecimal("kcal_100g"), rs.getBigDecimal("protein_100g"),
			rs.getBigDecimal("carbs_100g"), rs.getBigDecimal("fat_100g"), rs.getBigDecimal("fibre_100g"),
			rs.getString("portion_name"), rs.getBigDecimal("portion_g"), rs.getObject("owner_id", UUID.class),
			rs.getTimestamp("created_at").toInstant(), rs.getTimestamp("updated_at").toInstant());

}
