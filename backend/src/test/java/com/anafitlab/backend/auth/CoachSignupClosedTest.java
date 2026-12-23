package com.anafitlab.backend.auth;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.web.servlet.MockMvc;

import com.anafitlab.backend.support.IntegrationTestBase;

@TestPropertySource(properties = "app.signup.coach-enabled=false")
class CoachSignupClosedTest extends IntegrationTestBase {

	@Autowired
	MockMvc mockMvc;

	@Autowired
	JdbcTemplate jdbc;

	@Test
	void coachSignupIsRefusedAndCreatesNothing() throws Exception {
		mockMvc.perform(post("/api/v1/auth/register/coach").contentType(MediaType.APPLICATION_JSON)
				.content("""
						{"email":"closed@x.test","password":"correct-horse-1","firstName":"A","lastName":"B",
						"locale":"en","timezone":"Europe/Bucharest","consent":{"version":"2026-12-23","terms":true,"healthData":false}}"""))
				.andExpect(status().isForbidden())
				.andExpect(jsonPath("$.code").value("COACH_SIGNUP_CLOSED"));

		assertThat(jdbc.queryForObject("select count(*) from app_user where email = 'closed@x.test'", Integer.class))
				.isZero();
	}

}
