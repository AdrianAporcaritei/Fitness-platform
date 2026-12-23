package com.anafitlab.backend.common;

import static org.assertj.core.api.Assertions.assertThat;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.core.env.Environment;
import org.springframework.http.HttpStatusCode;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.TestPropertySource;
import org.springframework.web.client.RestClient;

import com.anafitlab.backend.support.IntegrationTestBase;

/** The settings only production uses, over real HTTP (MockMvc skips Tomcat's forwarded-header handling). */
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
@ActiveProfiles("prod")
@TestPropertySource(properties = "app.rate-limit.invite-ip.max=1")
class ProductionProfileTest extends IntegrationTestBase {

	@LocalServerPort
	int port;

	@Autowired
	Environment environment;

	private HttpStatusCode get(String path, String forwardedFor) {
		return RestClient.create("http://localhost:" + port).get().uri(path)
				.header("X-Forwarded-For", forwardedFor)
				.exchange((request, response) -> response.getStatusCode());
	}

	@Test
	void rateLimitsCountTheForwardedClientAddress() {
		assertThat(get("/api/v1/invites/NOPE", "203.0.113.1").value()).isEqualTo(404);
		assertThat(get("/api/v1/invites/NOPE", "203.0.113.1").value()).isEqualTo(429);
		assertThat(get("/api/v1/invites/NOPE", "203.0.113.2").value()).isEqualTo(404);
	}

	@Test
	void apiDocsAreNotServed() {
		assertThat(get("/openapi.yaml", "203.0.113.1").value()).isEqualTo(404);
		assertThat(get("/swagger-ui/index.html", "203.0.113.1").value()).isEqualTo(404);
		assertThat(get("/swagger-ui.html", "203.0.113.1").value()).isEqualTo(404);
	}

	@Test
	void healthIsPublicAndIgnoresTheMailServer() {
		assertThat(get("/actuator/health", "203.0.113.1").value()).isEqualTo(200);
	}

	@Test
	void mailRequiresEncryption() {
		assertThat(environment.getProperty("spring.mail.properties.mail.smtp.starttls.required")).isEqualTo("true");
	}

}
