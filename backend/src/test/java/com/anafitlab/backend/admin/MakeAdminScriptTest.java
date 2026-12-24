package com.anafitlab.backend.admin;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.sql.Connection;
import java.sql.SQLException;
import java.util.List;
import java.util.Map;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.EnumSource;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.ConnectionCallback;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.client.entity.RelationshipStatus;
import com.anafitlab.backend.support.AuditRows;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.TestFixtures;

import tools.jackson.databind.json.JsonMapper;

/** Runs deploy/make-admin.sql, the script that turns an empty coach account into the admin. */
class MakeAdminScriptTest extends IntegrationTestBase {

	private static final Path SCRIPT = Path.of("../deploy/make-admin.sql");

	private static final String EMAIL = "owner@x.test";

	@Autowired
	MockMvc mockMvc;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	JdbcTemplate jdbc;

	@Autowired
	JsonMapper json;

	@Autowired
	AuditRows audit;

	/** As make-admin.sh does it: the email in a session setting, then the script on the same connection. */
	private void makeAdmin(String email) throws IOException {
		String script = Files.readString(SCRIPT);
		jdbc.execute((ConnectionCallback<Void>) connection -> {
			try {
				setEmail(connection, email);
				try (var statement = connection.createStatement()) {
					statement.execute(script);
				}
			}
			finally {
				// the connection goes back to the pool
				try (var statement = connection.createStatement()) {
					statement.execute("RESET anafitlab.admin_email");
				}
			}
			return null;
		});
	}

	private static void setEmail(Connection connection, String email) throws SQLException {
		try (var statement = connection.prepareStatement("SELECT set_config('anafitlab.admin_email', ?, false)")) {
			statement.setString(1, email);
			statement.execute();
		}
	}

	private AppUser coach() {
		AppUser coach = fixtures.user(Role.COACH, UserStatus.ACTIVE, EMAIL);
		jdbc.update("INSERT INTO coach_profile (user_id) VALUES (?)", coach.getId());
		return coach;
	}

	private Map<?, ?> login() throws Exception {
		String body = json.writeValueAsString(Map.of("email", EMAIL, "password", TestFixtures.PASSWORD));
		String response = mockMvc
				.perform(post("/api/v1/auth/login").contentType(MediaType.APPLICATION_JSON).content(body))
				.andExpect(status().isOk()).andReturn().getResponse().getContentAsString();
		return json.readValue(response, Map.class);
	}

	private String column(AppUser user, String column) {
		return jdbc.queryForObject("SELECT " + column + " FROM app_user WHERE id = ?", String.class, user.getId());
	}

	private int count(String table, String where, AppUser user) {
		return jdbc.queryForObject("SELECT count(*) FROM " + table + " WHERE " + where, Integer.class, user.getId());
	}

	private List<AuditRows.AuditRow> updates() {
		return audit.all().stream().filter(row -> row.action().equals("UPDATE")).toList();
	}

	private void assertStillACoach(AppUser coach) {
		assertThat(column(coach, "role")).isEqualTo("COACH");
		assertThat(count("coach_profile", "user_id = ?", coach)).isOne();
		assertThat(count("refresh_token", "user_id = ? AND revoked_at IS NULL", coach)).isOne();
		assertThat(updates()).isEmpty();
	}

	private void assertRefused(String email, String reason) {
		assertThatThrownBy(() -> makeAdmin(email)).rootCause().hasMessageContaining(reason);
	}

	@Test
	void convertsAnEmptyCoach() throws Exception {
		AppUser coach = coach();
		login();
		String passwordHash = column(coach, "password_hash");

		makeAdmin("Owner@X.test");

		assertThat(column(coach, "role")).isEqualTo("ADMIN");
		assertThat(column(coach, "password_hash")).isEqualTo(passwordHash);
		assertThat(count("coach_profile", "user_id = ?", coach)).isZero();
		assertThat(count("refresh_token", "user_id = ? AND revoked_at IS NULL", coach)).isZero();
		assertThat(updates()).singleElement().satisfies(row -> {
			assertThat(row.actorUserId()).isNull();
			assertThat(row.entityType()).isEqualTo("app_user");
			assertThat(row.entityId()).isEqualTo(coach.getId());
			assertThat(row.subjectUserId()).isEqualTo(coach.getId());
			assertThat(row.details()).isEqualTo(Map.of("fields", List.of("role")));
		});
		mockMvc.perform(get("/api/v1/admin/overview").header(HttpHeaders.AUTHORIZATION,
				"Bearer " + login().get("accessToken"))).andExpect(status().isOk());
	}

	@Test
	void refusesACoachWithAClient() throws Exception {
		AppUser coach = coach();
		login();
		fixtures.link(coach, fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "client@x.test"), RelationshipStatus.ENDED);

		assertRefused(EMAIL, "Account still has data in coach_client");

		assertStillACoach(coach);
	}

	@Test
	void refusesACoachWithContent() throws Exception {
		AppUser coach = coach();
		login();
		jdbc.update("INSERT INTO exercise (name, primary_muscle_group, owner_id) VALUES ('Mine', 'CHEST', ?)",
				coach.getId());

		assertRefused(EMAIL, "Account still has data in exercise");

		assertStillACoach(coach);
		assertThat(count("exercise", "owner_id = ?", coach)).isOne();
	}

	@ParameterizedTest
	@EnumSource(value = UserStatus.class, names = "ACTIVE", mode = EnumSource.Mode.EXCLUDE)
	void refusesACoachThatIsNotActive(UserStatus accountStatus) {
		AppUser coach = coach();
		jdbc.update("UPDATE app_user SET status = ? WHERE id = ?", accountStatus.name(), coach.getId());

		assertRefused(EMAIL, "This account is " + accountStatus + ", only an ACTIVE coach can become the ADMIN");

		assertThat(column(coach, "role")).isEqualTo("COACH");
		assertThat(column(coach, "status")).isEqualTo(accountStatus.name());
		assertThat(count("coach_profile", "user_id = ?", coach)).isOne();
		assertThat(updates()).isEmpty();
	}

	@Test
	void refusesUnknownEmailAndClients() {
		AppUser client = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "client@x.test");

		assertRefused("nobody@x.test", "No account has this email");
		assertRefused("client@x.test", "This account is a CLIENT, only a COACH can become the ADMIN");

		assertThat(column(client, "role")).isEqualTo("CLIENT");
		assertThat(updates()).isEmpty();
	}

	@Test
	void refusesAnAccountThatIsAlreadyAdmin() throws Exception {
		coach();
		makeAdmin(EMAIL);

		assertRefused(EMAIL, "This account is already an ADMIN");

		assertThat(updates()).hasSize(1);
	}

}
