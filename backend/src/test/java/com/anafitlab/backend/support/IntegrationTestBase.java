package com.anafitlab.backend.support;

import javax.sql.DataSource;

import org.junit.jupiter.api.BeforeEach;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.core.io.ClassPathResource;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.datasource.init.ResourceDatabasePopulator;
import org.springframework.test.context.ActiveProfiles;

import com.anafitlab.backend.TestcontainersConfiguration;
import com.anafitlab.backend.common.ratelimit.RateLimiter;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import({TestcontainersConfiguration.class, TestSupportConfig.class})
public abstract class IntegrationTestBase {

	@Autowired
	private JdbcTemplate jdbc;

	@Autowired
	private DataSource dataSource;

	@Autowired
	private MutableClock clock;

	@Autowired
	private RateLimiter rateLimiter;

	@Autowired
	private RecordingEmailSender emailSender;

	@BeforeEach
	void resetState() {
		clock.set(TestSupportConfig.START);
		rateLimiter.reset();
		emailSender.clear();
		jdbc.execute("TRUNCATE app_user, coach_profile, coach_client, coach_invite, refresh_token, user_action_token, client_profile, medical_info, goal, exercise, workout, workout_exercise, workout_set, progress_measurement, audit_log, food, recipe, recipe_ingredient, meal_plan, meal_plan_day, meal, meal_item, meal_item_ingredient CASCADE");
		new ResourceDatabasePopulator(new ClassPathResource("db/migration/V5__seed_global_exercises.sql")).execute(dataSource);
		new ResourceDatabasePopulator(new ClassPathResource("db/migration/V18__seed_food_library.sql")).execute(dataSource);
	}

}
