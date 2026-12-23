package com.anafitlab.backend.auth;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.TestFixtures;

@TestPropertySource(properties = "app.signup.coach-enabled=false")
class CoachSignupClosedTest extends IntegrationTestBase {

	@Autowired
	MockMvc mockMvc;

	@Autowired
	JdbcTemplate jdbc;

	@Autowired
	TestFixtures fixtures;

	private ResultActions signup() throws Exception {
		return mockMvc.perform(post("/api/v1/auth/register/coach").contentType(MediaType.APPLICATION_JSON)
				.content("""
						{"email":"closed@x.test","password":"correct-horse-1","firstName":"A","lastName":"B",
						"locale":"en","timezone":"Europe/Bucharest","consent":{"version":"2026-12-23","terms":true,"healthData":false}}"""));
	}

	@Test
	void coachSignupIsRefusedAndCreatesNothing() throws Exception {
		signup().andExpect(status().isForbidden())
				.andExpect(jsonPath("$.code").value("COACH_SIGNUP_CLOSED"));

		assertThat(jdbc.queryForObject("select count(*) from app_user where email = 'closed@x.test'", Integer.class))
				.isZero();
	}

	@Test
	void anAdminCanOpenSignupOverTheEnvironment() throws Exception {
		AppUser admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, "admin@x.test");
		mockMvc.perform(put("/api/v1/admin/settings/coach-signup")
				.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(admin))
				.contentType(MediaType.APPLICATION_JSON)
				.content("{\"enabled\":true}"))
				.andExpect(status().isOk());

		signup().andExpect(status().isCreated());
	}

}
