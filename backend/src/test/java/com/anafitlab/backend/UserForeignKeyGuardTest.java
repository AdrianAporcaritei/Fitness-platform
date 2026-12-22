package com.anafitlab.backend;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;

import com.anafitlab.backend.support.IntegrationTestBase;

/**
 * Account deletion relies on the database cascade. A table is "owned" when it cascades from app_user, directly or
 * through another owned table; every FK pointing at app_user or an owned table must then CASCADE or SET NULL, or
 * deleting an account would fail on it.
 */
class UserForeignKeyGuardTest extends IntegrationTestBase {

	private static final String DEFERRED_REFERENCE = "deferred reference; a client-owned target is only used inside "
			+ "that client's own cascading rows (§4 food rules)";

	/** table.column -> why this FK may be neither CASCADE nor SET NULL */
	private static final Map<String, String> ALLOWED = Map.of(
			"recipe_ingredient.food_id", DEFERRED_REFERENCE,
			"meal_item.food_id", DEFERRED_REFERENCE,
			"meal_item.recipe_id", DEFERRED_REFERENCE,
			"meal_item_ingredient.food_id", DEFERRED_REFERENCE,
			"workout_exercise.exercise_id", DEFERRED_REFERENCE);

	@Autowired
	JdbcTemplate jdbc;

	private record ForeignKey(String table, String column, String target, String onDelete) {
	}

	@Test
	void everyPathFromAppUserCascadesOrNulls() {
		List<ForeignKey> keys = foreignKeys();
		Set<String> owned = new HashSet<>(Set.of("app_user"));
		boolean grew = true;
		while (grew) {
			grew = false;
			for (ForeignKey key : keys) {
				if (key.onDelete().equals("CASCADE") && owned.contains(key.target())) {
					grew |= owned.add(key.table());
				}
			}
		}

		List<String> failures = new ArrayList<>();
		for (ForeignKey key : keys) {
			String name = key.table() + "." + key.column();
			if (owned.contains(key.target()) && !key.onDelete().equals("CASCADE") && !key.onDelete().equals("SET NULL")
					&& !ALLOWED.containsKey(name)) {
				failures.add(name + " -> " + key.target() + " is ON DELETE " + key.onDelete()
						+ "; make it CASCADE or SET NULL (CLAUDE.md account deletion rule) or allowlist it with a reason");
			}
		}

		assertThat(owned).contains("coach_client", "message", "meal_item_ingredient");
		assertThat(failures).isEmpty();
	}

	private List<ForeignKey> foreignKeys() {
		return jdbc.query("""
				SELECT c.conrelid::regclass::text AS source,
				       (SELECT string_agg(a.attname, ',' ORDER BY k.n)
				          FROM unnest(c.conkey) WITH ORDINALITY AS k(attnum, n)
				          JOIN pg_attribute a ON a.attrelid = c.conrelid AND a.attnum = k.attnum) AS columns,
				       c.confrelid::regclass::text AS target,
				       CASE c.confdeltype WHEN 'c' THEN 'CASCADE' WHEN 'n' THEN 'SET NULL' WHEN 'd' THEN 'SET DEFAULT'
				            WHEN 'r' THEN 'RESTRICT' ELSE 'NO ACTION' END AS on_delete
				  FROM pg_constraint c
				 WHERE c.contype = 'f' AND c.connamespace = 'public'::regnamespace
				 ORDER BY 1, 2""",
				(rs, row) -> new ForeignKey(rs.getString("source"), rs.getString("columns"), rs.getString("target"),
						rs.getString("on_delete")));
	}

}
