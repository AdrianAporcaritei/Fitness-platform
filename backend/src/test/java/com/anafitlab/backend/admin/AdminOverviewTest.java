package com.anafitlab.backend.admin;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.sql.Timestamp;
import java.time.Duration;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.auth.service.CoachSignup;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.MutableClock;
import com.anafitlab.backend.support.TestFixtures;

class AdminOverviewTest extends IntegrationTestBase {

	@Autowired
	MockMvc mockMvc;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	JdbcTemplate jdbc;

	@Autowired
	MutableClock clock;

	@Autowired
	CoachSignup coachSignup;

	private AppUser admin() {
		return fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "admin@x.test");
	}

	private ResultActions overview(AppUser actor) throws Exception {
		var request = get("/api/v1/admin/overview");
		if (actor != null) {
			request.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor));
		}
		return mockMvc.perform(request);
	}

	private void createdAt(AppUser user, Duration ago) {
		jdbc.update("UPDATE app_user SET created_at = ? WHERE id = ?", Timestamp.from(clock.instant().minus(ago)),
				user.getId());
	}

	@Test
	void needsAdmin() throws Exception {
		overview(null).andExpect(status().isUnauthorized());
		overview(fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach@x.test")).andExpect(status().isForbidden());
		overview(fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "client@x.test")).andExpect(status().isForbidden());
	}

	@Test
	void countsCoachesClientsPendingAndSuspendedWithoutAdmins() throws Exception {
		fixtures.user(Role.COACH, UserStatus.ACTIVE, "c1@x.test");
		fixtures.user(Role.COACH, UserStatus.PENDING, "c2@x.test");
		fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "k1@x.test");
		fixtures.user(Role.CLIENT, UserStatus.SUSPENDED, "k2@x.test");
		fixtures.user(Role.CLIENT, UserStatus.PENDING, "k3@x.test");
		fixtures.user(Role.ADMIN, UserStatus.PENDING, "a2@x.test");
		fixtures.user(Role.ADMIN, UserStatus.SUSPENDED, "a3@x.test");

		overview(admin()).andExpect(status().isOk())
				.andExpect(jsonPath("$.coaches").value(2))
				.andExpect(jsonPath("$.clients").value(3))
				.andExpect(jsonPath("$.pending").value(2))
				.andExpect(jsonPath("$.suspended").value(1));
	}

	@Test
	void signupWindowsAreRolling() throws Exception {
		createdAt(fixtures.user(Role.COACH, UserStatus.ACTIVE, "d6@x.test"), Duration.ofDays(6));
		createdAt(fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "d8@x.test"), Duration.ofDays(8));
		createdAt(fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "d29@x.test"), Duration.ofDays(29));
		createdAt(fixtures.user(Role.COACH, UserStatus.ACTIVE, "d31@x.test"), Duration.ofDays(31));
		AppUser admin = admin();
		createdAt(admin, Duration.ofDays(1));

		overview(admin).andExpect(status().isOk())
				.andExpect(jsonPath("$.signupsLast7Days").value(1))
				.andExpect(jsonPath("$.signupsLast30Days").value(3));
	}

	@Test
	void reportsTheSignupSwitch() throws Exception {
		AppUser admin = admin();
		overview(admin).andExpect(jsonPath("$.coachSignupEnabled").value(true));

		coachSignup.setEnabled(new CurrentUser(admin.getId(), Role.ADMIN), false);

		overview(admin).andExpect(jsonPath("$.coachSignupEnabled").value(false));
	}

}
