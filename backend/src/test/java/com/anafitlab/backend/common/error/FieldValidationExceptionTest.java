package com.anafitlab.backend.common.error;

import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;

import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.TestFixtures;

class FieldValidationExceptionTest extends IntegrationTestBase {

	@Autowired
	MockMvc mockMvc;

	@Autowired
	TestFixtures fixtures;

	@Test
	void fieldViolationBecomesValidationFailedWithFieldAndCode() throws Exception {
		String authorization = fixtures.bearer(fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "client@x.test"));
		mockMvc.perform(MockMvcRequestBuilders.get("/api/v1/test/field-violation")
				.header(HttpHeaders.AUTHORIZATION, authorization))
				.andExpect(status().isBadRequest())
				.andExpect(jsonPath("$.code").value("VALIDATION_FAILED"))
				.andExpect(jsonPath("$.errors.length()").value(1))
				.andExpect(jsonPath("$.errors[0].field").value("heightCm"))
				.andExpect(jsonPath("$.errors[0].code").value("OUT_OF_RANGE"));
	}

}
