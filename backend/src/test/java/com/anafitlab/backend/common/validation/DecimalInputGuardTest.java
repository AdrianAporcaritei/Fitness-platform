package com.anafitlab.backend.common.validation;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.util.concurrent.TimeUnit;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.Timeout;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.TestFixtures;

/**
 * Numbers like {@code 1e99999999} are tiny on the wire but rounding them ({@code setScale}) builds a number with
 * millions of digits; they must be rejected while parsing, before any request object rounds them.
 */
class DecimalInputGuardTest extends IntegrationTestBase {

	@Autowired
	MockMvc mockMvc;

	@Autowired
	TestFixtures fixtures;

	private ResultActions send(MockHttpServletRequestBuilder request, AppUser actor, String body) throws Exception {
		return mockMvc.perform(request.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor))
			.contentType(MediaType.APPLICATION_JSON)
			.content(body));
	}

	private AppUser client() {
		return fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "cl@x.test");
	}

	@Test
	@Timeout(value = 10, unit = TimeUnit.SECONDS, threadMode = Timeout.ThreadMode.SEPARATE_THREAD)
	void hugeExponentIsRejectedFast() throws Exception {
		AppUser client = client();
		for (String number : new String[] { "1e99999999", "-1e99999999", "1e-99999999", "1E9999999" }) {
			send(post("/api/v1/clients/{id}/measurements", client.getId()), client,
					"{\"measuredOn\":\"2026-01-10\",\"weightKg\":" + number + "}")
				.andExpect(status().isBadRequest())
				.andExpect(jsonPath("$.code").value("MALFORMED_REQUEST"));
		}
	}

	@Test
	@Timeout(value = 10, unit = TimeUnit.SECONDS, threadMode = Timeout.ThreadMode.SEPARATE_THREAD)
	void hugeExponentAsStringIsRejectedFast() throws Exception {
		AppUser client = client();
		send(post("/api/v1/clients/{id}/measurements", client.getId()), client,
				"{\"measuredOn\":\"2026-01-10\",\"weightKg\":\"1e99999999\"}")
			.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("MALFORMED_REQUEST"));
	}

	@Test
	@Timeout(value = 10, unit = TimeUnit.SECONDS, threadMode = Timeout.ThreadMode.SEPARATE_THREAD)
	void guardCoversOtherEndpoints() throws Exception {
		AppUser client = client();
		send(put("/api/v1/clients/{id}/profile", client.getId()), client,
				"{\"birthDate\":\"1990-01-01\",\"sex\":\"FEMALE\",\"heightCm\":1e99999999,\"activityLevel\":\"MODERATE\"}")
			.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("MALFORMED_REQUEST"));
		send(post("/api/v1/clients/{id}/goals", client.getId()), client,
				"{\"type\":\"WEIGHT_LOSS\",\"description\":\"Lose\",\"targetValue\":1e99999999,\"unit\":\"KG\"}")
			.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("MALFORMED_REQUEST"));
	}

	@Test
	void ordinaryAndLargeButSaneNumbersStillReachValidation() throws Exception {
		AppUser client = client();
		send(post("/api/v1/clients/{id}/measurements", client.getId()), client,
				"{\"measuredOn\":\"2026-01-10\",\"weightKg\":72.45,\"bodyFatPct\":1.85e1}")
			.andExpect(status().isCreated())
			.andExpect(jsonPath("$.weightKg").value(72.45))
			.andExpect(jsonPath("$.bodyFatPct").value(18.5));
		send(post("/api/v1/clients/{id}/measurements", client.getId()), client,
				"{\"measuredOn\":\"2026-01-10\",\"weightKg\":1e12}")
			.andExpect(status().isBadRequest())
			.andExpect(jsonPath("$.code").value("VALIDATION_FAILED"))
			.andExpect(jsonPath("$.errors[0].field").value("weightKg"))
			.andExpect(jsonPath("$.errors[0].code").value("OUT_OF_RANGE"));
	}

}
