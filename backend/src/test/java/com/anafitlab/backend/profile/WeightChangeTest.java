package com.anafitlab.backend.profile;

import static org.assertj.core.api.Assertions.assertThat;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.Optional;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.profile.service.MeasurementService;
import com.anafitlab.backend.profile.service.WeightOn;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.TestFixtures;

/** The 30-day weight comparison behind the overview's Weight tile. */
class WeightChangeTest extends IntegrationTestBase {

	@Autowired
	MeasurementService service;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	JdbcTemplate jdbc;

	private AppUser client;

	@BeforeEach
	void setUp() {
		client = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "client@x.test");
	}

	private void weigh(String date, String kg) {
		jdbc.update("INSERT INTO progress_measurement (client_id, recorded_by, measured_on, weight_kg)"
				+ " VALUES (?, ?, ?::date, ?::numeric)", client.getId(), client.getId(), date, kg);
	}

	@Test
	void changeAgainstLatestAtLeast30DaysEarlier() {
		weigh("2026-11-01", "84.0");
		weigh("2026-11-20", "83.0");
		weigh("2026-12-09", "82.4");

		WeightOn w = service.weightOn(client.getId(), LocalDate.parse("2026-12-09")).orElseThrow();

		assertThat(w.kg()).isEqualByComparingTo("82.4");
		assertThat(w.measuredOn()).isEqualTo(LocalDate.parse("2026-12-09"));
		assertThat(w.changeKg()).isEqualByComparingTo(new BigDecimal("-1.6"));
		assertThat(w.comparedOn()).isEqualTo(LocalDate.parse("2026-11-01"));
	}

	@Test
	void onlyRecentWeighInsGiveNullChange() {
		weigh("2026-11-20", "83.0");
		weigh("2026-12-09", "82.4");

		WeightOn w = service.weightOn(client.getId(), LocalDate.parse("2026-12-09")).orElseThrow();

		assertThat(w.kg()).isEqualByComparingTo("82.4");
		assertThat(w.changeKg()).isNull();
		assertThat(w.comparedOn()).isNull();
	}

	@Test
	void noWeighInBeforeChosenDayGivesNullWeight() {
		weigh("2026-12-09", "82.4");

		Optional<WeightOn> w = service.weightOn(client.getId(), LocalDate.parse("2026-12-08"));

		assertThat(w).isEmpty();
	}

}
