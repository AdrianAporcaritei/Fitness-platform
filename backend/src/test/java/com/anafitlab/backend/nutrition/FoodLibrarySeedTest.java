package com.anafitlab.backend.nutrition;

import static org.assertj.core.api.Assertions.assertThat;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;

import com.anafitlab.backend.support.IntegrationTestBase;

class FoodLibrarySeedTest extends IntegrationTestBase {

	@Autowired
	JdbcTemplate jdbc;

	private long count(String sql) {
		return jdbc.queryForObject(sql, Long.class);
	}

	@Test
	void seedsAllLibraryFoods() {
		assertThat(count("SELECT count(*) FROM food WHERE source = 'SYSTEM' AND owner_id IS NULL AND deleted_at IS NULL"))
				.isEqualTo(166);
	}

	@Test
	void everyFoodHasRomanianTranslation() {
		assertThat(count("""
				SELECT count(*) FROM food f
				WHERE f.source = 'SYSTEM'
				  AND NOT EXISTS (SELECT 1 FROM food_translation t WHERE t.food_id = f.id AND t.locale = 'ro')
				""")).isZero();
		assertThat(count("SELECT count(*) FROM food_translation WHERE locale <> 'ro'")).isZero();
	}

	@Test
	void namesAreUnique() {
		assertThat(count("SELECT count(DISTINCT lower(name)) FROM food WHERE source = 'SYSTEM'"))
				.isEqualTo(count("SELECT count(*) FROM food WHERE source = 'SYSTEM'"));
		assertThat(count("SELECT count(DISTINCT lower(name)) FROM food_translation WHERE locale = 'ro'"))
				.isEqualTo(count("SELECT count(*) FROM food_translation WHERE locale = 'ro'"));
	}

	@Test
	void portionTranslatedExactlyWhenPresent() {
		assertThat(count("""
				SELECT count(*) FROM food f JOIN food_translation t ON t.food_id = f.id AND t.locale = 'ro'
				WHERE f.source = 'SYSTEM' AND (f.portion_name IS NULL) <> (t.portion_name IS NULL)
				""")).isZero();
	}

	@Test
	void fibreAlwaysSet() {
		assertThat(count("SELECT count(*) FROM food WHERE source = 'SYSTEM' AND fibre_100g IS NULL")).isZero();
	}

	@Test
	void energyMatchesMacros() {
		List<Map<String, Object>> rows = jdbc.queryForList("""
				SELECT name, kcal_100g, protein_100g, carbs_100g, fat_100g, fibre_100g FROM food
				WHERE source = 'SYSTEM' AND name NOT IN ('Beer', 'Red wine')
				ORDER BY name
				""");
		assertThat(rows).isNotEmpty();
		List<String> offenders = new ArrayList<>();
		for (Map<String, Object> row : rows) {
			double kcal = num(row, "kcal_100g");
			double computed = 4 * num(row, "protein_100g") + 4 * num(row, "carbs_100g") + 9 * num(row, "fat_100g")
					+ 2 * num(row, "fibre_100g");
			if (Math.abs(kcal - computed) > Math.max(20, 0.12 * kcal)) {
				offenders.add("%s: kcal %.1f vs macros %.1f".formatted(row.get("name"), kcal, computed));
			}
		}
		assertThat(offenders).as("foods whose kcal does not match their macros").isEmpty();
	}

	@Test
	void knownValues() {
		Map<String, Object> egg = jdbc.queryForMap("""
				SELECT f.portion_g, t.name AS ro_name, t.portion_name AS ro_portion
				FROM food f JOIN food_translation t ON t.food_id = f.id AND t.locale = 'ro'
				WHERE f.source = 'SYSTEM' AND f.name = 'Whole egg'
				""");
		assertThat((BigDecimal) egg.get("portion_g")).isEqualByComparingTo("50.0");
		assertThat(egg.get("ro_name")).isEqualTo("Ou întreg");
		assertThat(egg.get("ro_portion")).isEqualTo("ou");

		Map<String, Object> oil = jdbc.queryForMap(
				"SELECT fat_100g, carbs_100g FROM food WHERE source = 'SYSTEM' AND name = 'Olive oil'");
		assertThat((BigDecimal) oil.get("fat_100g")).isGreaterThanOrEqualTo(new BigDecimal("99.0"));
		assertThat((BigDecimal) oil.get("carbs_100g")).isEqualByComparingTo("0.0");
	}

	private static double num(Map<String, Object> row, String column) {
		return ((BigDecimal) row.get(column)).doubleValue();
	}

}
