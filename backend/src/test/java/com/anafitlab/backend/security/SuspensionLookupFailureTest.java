package com.anafitlab.backend.security;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;

import java.util.Map;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.dao.DataAccessResourceFailureException;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.web.client.RestClient;

import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.common.security.SuspendedUsers;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.TestFixtures;

import tools.jackson.databind.json.JsonMapper;

/**
 * A database failure while a token is checked is a 500, not a 401, which would make the app sign the user out.
 * Over real HTTP: MockMvc does not dispatch to /error.
 */
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class SuspensionLookupFailureTest extends IntegrationTestBase {

	private record Reply(int status, MediaType type, Map<?, ?> body) {
	}

	@LocalServerPort
	int port;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	JsonMapper json;

	@MockitoBean
	SuspendedUsers suspendedUsers;

	private Reply get(String path, String bearer) {
		return RestClient.create("http://localhost:" + port).get().uri(path).headers(headers -> {
			headers.set(HttpHeaders.ACCEPT_LANGUAGE, "ro");
			if (bearer != null) {
				headers.set(HttpHeaders.AUTHORIZATION, bearer);
			}
		}).exchange((request, response) -> new Reply(response.getStatusCode().value(),
				response.getHeaders().getContentType(), json.readValue(response.getBody(), Map.class)));
	}

	private static void assertProblem(Reply reply, int status, String code) {
		assertThat(reply.status()).isEqualTo(status);
		assertThat(reply.type().isCompatibleWith(MediaType.APPLICATION_PROBLEM_JSON)).isTrue();
		assertThat(reply.body().get("code")).isEqualTo(code);
		assertThat(reply.body().get("status")).isEqualTo(status);
	}

	@Test
	void failedLookupIsAnInternalError() {
		String bearer = fixtures.bearer(fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach@x.test"));
		assertThat(get("/api/v1/me", bearer).status()).isEqualTo(200);
		when(suspendedUsers.isSuspended(any())).thenThrow(new DataAccessResourceFailureException("db down"));

		Reply reply = get("/api/v1/me", bearer);

		assertProblem(reply, 500, "INTERNAL_ERROR");
		assertThat(reply.body().toString()).doesNotContain("db down");
	}

	@Test
	void badAndMissingTokensAreStillUnauthorized() {
		assertProblem(get("/api/v1/me", "Bearer not-a-token"), 401, "UNAUTHORIZED");
		assertProblem(get("/api/v1/me", null), 401, "UNAUTHORIZED");
	}

	@Test
	void errorPathIsNotPublic() {
		assertProblem(get("/error", null), 401, "UNAUTHORIZED");
	}

}
