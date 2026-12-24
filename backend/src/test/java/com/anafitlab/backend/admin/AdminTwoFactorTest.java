package com.anafitlab.backend.admin;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatExceptionOfType;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Duration;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Map;
import java.util.stream.LongStream;

import javax.sql.DataSource;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.ResultMatcher;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;
import org.springframework.transaction.support.TransactionTemplate;

import com.anafitlab.backend.admin.dto.BackupCodeList;
import com.anafitlab.backend.admin.dto.TwoFactorActionRequest;
import com.anafitlab.backend.admin.dto.TwoFactorConfirmRequest;
import com.anafitlab.backend.admin.dto.TwoFactorSetup;
import com.anafitlab.backend.admin.dto.TwoFactorSetupRequest;
import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.auth.service.NewTwoFactorKey;
import com.anafitlab.backend.auth.service.RefreshTokenService;
import com.anafitlab.backend.auth.service.TwoFactorCrypto;
import com.anafitlab.backend.auth.service.TwoFactorService;
import com.anafitlab.backend.auth.util.Base32;
import com.anafitlab.backend.auth.util.Totp;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.support.AuditRows;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.MutableClock;
import com.anafitlab.backend.support.RecordingEmailSender;
import com.anafitlab.backend.support.RowLockRace;
import com.anafitlab.backend.support.TestFixtures;

import tools.jackson.databind.json.JsonMapper;

class AdminTwoFactorTest extends IntegrationTestBase {

	private static final String EMAIL = "admin@x.test";

	private static final String LOCK_STATE = "SELECT 1 FROM user_two_factor WHERE user_id = ? FOR UPDATE";

	@Autowired
	MockMvc mockMvc;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	JdbcTemplate jdbc;

	@Autowired
	DataSource dataSource;

	@Autowired
	JsonMapper json;

	@Autowired
	AuditRows audit;

	@Autowired
	RecordingEmailSender emails;

	@Autowired
	MutableClock clock;

	@Autowired
	RefreshTokenService refreshTokens;

	@Autowired
	TwoFactorCrypto crypto;

	@Autowired
	TwoFactorService twoFactor;

	@Autowired
	TransactionTemplate transaction;

	private AppUser admin;

	private String session;

	@BeforeEach
	void createAdmin() {
		admin = fixtures.user(Role.ADMIN, UserStatus.ACTIVE, EMAIL);
		session = refreshTokens.startFamily(admin).raw();
	}

	// --- requests ---------------------------------------------------------

	private ResultActions as(AppUser actor, MockHttpServletRequestBuilder request) throws Exception {
		if (actor != null) {
			request.header(HttpHeaders.AUTHORIZATION, fixtures.bearer(actor));
		}
		return mockMvc.perform(request);
	}

	private MockHttpServletRequestBuilder request(String path, Map<String, ?> body) {
		return post("/api/v1" + path).contentType(MediaType.APPLICATION_JSON).content(json.writeValueAsString(body));
	}

	private ResultActions state() throws Exception {
		return as(admin, get("/api/v1/admin/two-factor"));
	}

	private ResultActions setup(String password) throws Exception {
		return as(admin, request("/admin/two-factor/setup", Map.of("password", password)));
	}

	private ResultActions confirm(String code) throws Exception {
		return as(admin, request("/admin/two-factor/confirm", Map.of("code", code, "refreshToken", session)));
	}

	private ResultActions newBackupCodes(String code) throws Exception {
		return as(admin, request("/admin/two-factor/backup-codes",
				Map.of("password", TestFixtures.PASSWORD, "code", code)));
	}

	private ResultActions disable(String password, String code) throws Exception {
		return as(admin, request("/admin/two-factor/disable", Map.of("password", password, "code", code)));
	}

	private ResultActions refresh(String token) throws Exception {
		return as(null, request("/auth/refresh", Map.of("refreshToken", token)));
	}

	private Map<?, ?> body(ResultActions result) throws Exception {
		return json.readValue(result.andReturn().getResponse().getContentAsString(), Map.class);
	}

	@SuppressWarnings("unchecked")
	private List<String> backupCodes(ResultActions result) throws Exception {
		return (List<String>) body(result.andExpect(status().isOk())).get("backupCodes");
	}

	/** Turned on with the current period's code, which is then used up; returns the backup codes. */
	private List<String> turnOn() throws Exception {
		setup(TestFixtures.PASSWORD).andExpect(status().isOk());
		return backupCodes(confirm(code()));
	}

	// --- codes ------------------------------------------------------------

	private byte[] key() {
		return crypto.decrypt(jdbc.queryForObject("SELECT secret_encrypted FROM user_two_factor WHERE user_id = ?",
				String.class, admin.getId()), admin.getId());
	}

	private String code() {
		return Totp.code(key(), Totp.step(clock.instant()));
	}

	private String nextCode() {
		clock.advance(Duration.ofSeconds(30));
		return code();
	}

	/** Not the code of any period the server could accept. */
	private String wrongCode() {
		long now = Totp.step(clock.instant());
		List<String> valid = LongStream.rangeClosed(now - 1, now + 1).mapToObj(step -> Totp.code(key(), step)).toList();
		return List.of("000000", "111111", "222222", "333333").stream().filter(c -> !valid.contains(c)).findFirst()
				.orElseThrow();
	}

	// --- assertions -------------------------------------------------------

	private static ResultMatcher error(String code) {
		return jsonPath("$.code").value(code);
	}

	private void assertState(boolean enabled, int backupCodesLeft) throws Exception {
		state().andExpect(status().isOk()).andExpect(jsonPath("$.enabled").value(enabled))
				.andExpect(jsonPath("$.backupCodesLeft").value(backupCodesLeft));
	}

	private int rows(String table) {
		return jdbc.queryForObject("SELECT count(*) FROM " + table, Integer.class);
	}

	private List<Object> auditReasons() {
		List<AuditRows.AuditRow> updates = audit.all().stream().filter(row -> row.action().equals("UPDATE")).toList();
		assertThat(updates).allSatisfy(row -> {
			assertThat(row.entityType()).isEqualTo("app_user");
			assertThat(row.actorUserId()).isEqualTo(admin.getId());
			assertThat(row.entityId()).isEqualTo(admin.getId());
			assertThat(row.subjectUserId()).isEqualTo(admin.getId());
			assertThat(row.details()).containsOnlyKeys("reason");
		});
		return updates.stream().map(row -> row.details().get("reason")).toList();
	}

	/** Both requests wait for the same row lock, then run at once; returns their statuses in ascending order. */
	private List<Integer> atOnce(String path, Map<String, ?> body) throws Exception {
		String bearer = fixtures.bearer(admin);
		List<Integer> statuses = Collections.synchronizedList(new ArrayList<>());
		Runnable call = () -> {
			try {
				statuses.add(mockMvc.perform(request(path, body).header(HttpHeaders.AUTHORIZATION, bearer)).andReturn()
						.getResponse().getStatus());
			}
			catch (Exception e) {
				throw new IllegalStateException(e);
			}
		};
		assertThat(RowLockRace.runAll(dataSource, LOCK_STATE, admin.getId(), call, call)).containsOnlyNulls();
		return statuses.stream().sorted().toList();
	}

	// --- tests ------------------------------------------------------------

	@Test
	void offByDefault() throws Exception {
		assertState(false, 0);
	}

	@Test
	void setupNeedsThePassword() throws Exception {
		setup("wrong-password-1").andExpect(status().isBadRequest()).andExpect(error("INVALID_CURRENT_PASSWORD"));
		setup(" ").andExpect(status().isBadRequest()).andExpect(jsonPath("$.errors[0].code").value("REQUIRED"));

		assertThat(rows("user_two_factor")).isZero();
	}

	@Test
	void setupReturnsTheKeyAsTextAndAsAnAuthenticatorLink() throws Exception {
		Map<?, ?> setup = body(setup(TestFixtures.PASSWORD).andExpect(status().isOk()));

		assertThat(setup.get("secret")).isEqualTo(Base32.encode(key()));
		assertThat(setup.get("otpauthUri")).isEqualTo(Totp.uri(key(), EMAIL));
	}

	@Test
	void confirmTurnsItOnAndReturnsTenCodes() throws Exception {
		List<String> codes = turnOn();

		assertThat(codes).hasSize(10).doesNotHaveDuplicates()
				.allSatisfy(code -> assertThat(code).matches("[0-9A-Z]{5}-[0-9A-Z]{5}"));
		assertState(true, 10);
		assertThat(emails.lastTo(EMAIL).subject()).isEqualTo("Two-factor login for Ana Fit Lab is on");
		assertThat(auditReasons()).containsExactly("TWO_FACTOR_ON");
	}

	@Test
	void unconfirmedSetupChangesNothing() throws Exception {
		setup(TestFixtures.PASSWORD).andExpect(status().isOk());

		assertState(false, 0);
		as(null, request("/auth/login", Map.of("email", EMAIL, "password", TestFixtures.PASSWORD)))
				.andExpect(status().isOk());
		newBackupCodes(code()).andExpect(status().isConflict()).andExpect(error("TWO_FACTOR_OFF"));
		disable(TestFixtures.PASSWORD, code()).andExpect(status().isConflict()).andExpect(error("TWO_FACTOR_OFF"));
		assertThat(emails.sent()).isEmpty();
		assertThat(auditReasons()).isEmpty();
	}

	@Test
	void startingAgainReplacesTheKey() throws Exception {
		setup(TestFixtures.PASSWORD).andExpect(status().isOk());
		String first = code();
		setup(TestFixtures.PASSWORD).andExpect(status().isOk());

		confirm(first).andExpect(status().isBadRequest()).andExpect(error("INVALID_TWO_FACTOR_CODE"));
		confirm(code()).andExpect(status().isOk());
		assertThat(rows("user_two_factor")).isOne();
	}

	@Test
	void confirmKeepsOnlyThisSession() throws Exception {
		String other = refreshTokens.startFamily(admin).raw();

		turnOn();

		refresh(other).andExpect(status().isUnauthorized());
		refresh(session).andExpect(status().isOk());
	}

	@Test
	void aWrongFirstCodeLeavesItOffAndEverySessionOpen() throws Exception {
		String other = refreshTokens.startFamily(admin).raw();
		setup(TestFixtures.PASSWORD).andExpect(status().isOk());

		confirm(wrongCode()).andExpect(status().isBadRequest()).andExpect(error("INVALID_TWO_FACTOR_CODE"));

		assertState(false, 0);
		refresh(other).andExpect(status().isOk());
		confirm(code()).andExpect(status().isOk());
	}

	@Test
	void confirmWithoutSetupIs409() throws Exception {
		confirm("123456").andExpect(status().isConflict()).andExpect(error("TWO_FACTOR_NOT_STARTED"));
	}

	@Test
	void setupAndConfirmWhileOnAre409() throws Exception {
		turnOn();
		byte[] key = key();

		setup(TestFixtures.PASSWORD).andExpect(status().isConflict()).andExpect(error("TWO_FACTOR_ALREADY_ON"));
		confirm(nextCode()).andExpect(status().isConflict()).andExpect(error("TWO_FACTOR_ALREADY_ON"));

		assertThat(key()).isEqualTo(key);
		assertState(true, 10);
	}

	/** A second tab starts again while the first one confirms: the confirmed key must survive. */
	@Test
	void setupWaitingForAConfirmationIs409() throws Exception {
		setup(TestFixtures.PASSWORD).andExpect(status().isOk());
		byte[] key = key();
		String bearer = fixtures.bearer(admin);

		Throwable outcome = RowLockRace.run(dataSource, LOCK_STATE,
				"UPDATE user_two_factor SET enabled_at = now() WHERE user_id = ?", admin.getId(), () -> {
					try {
						mockMvc.perform(request("/admin/two-factor/setup", Map.of("password", TestFixtures.PASSWORD))
								.header(HttpHeaders.AUTHORIZATION, bearer)).andExpect(status().isConflict())
								.andExpect(error("TWO_FACTOR_ALREADY_ON"));
					}
					catch (Exception e) {
						throw new IllegalStateException(e);
					}
				});

		assertThat(outcome).isNull();
		assertThat(key()).isEqualTo(key);
	}

	@Test
	void newBackupCodesReplaceTheOldOnes() throws Exception {
		List<String> old = turnOn();

		List<String> replaced = backupCodes(newBackupCodes(nextCode()));

		assertThat(replaced).hasSize(10).doesNotContainAnyElementsOf(old);
		assertState(true, 10);
		newBackupCodes(old.get(0)).andExpect(status().isBadRequest()).andExpect(error("INVALID_TWO_FACTOR_CODE"));
		assertThat(auditReasons()).containsExactly("TWO_FACTOR_ON", "TWO_FACTOR_BACKUP_CODES");
	}

	@Test
	void newBackupCodesNeedThePassword() throws Exception {
		turnOn();

		as(admin, request("/admin/two-factor/backup-codes", Map.of("password", "wrong-password-1", "code", nextCode())))
				.andExpect(status().isBadRequest()).andExpect(error("INVALID_CURRENT_PASSWORD"));

		assertThat(auditReasons()).containsExactly("TWO_FACTOR_ON");
	}

	@Test
	void disableNeedsPasswordAndCode() throws Exception {
		turnOn();
		String code = nextCode();

		disable("wrong-password-1", code).andExpect(status().isBadRequest())
				.andExpect(error("INVALID_CURRENT_PASSWORD"));
		disable(TestFixtures.PASSWORD, wrongCode()).andExpect(status().isBadRequest())
				.andExpect(error("INVALID_TWO_FACTOR_CODE"));
		for (Map<String, String> incomplete : List.of(Map.of("code", code), Map.of("password", TestFixtures.PASSWORD),
				Map.of("password", TestFixtures.PASSWORD, "code", " "))) {
			as(admin, request("/admin/two-factor/disable", incomplete)).andExpect(status().isBadRequest())
					.andExpect(jsonPath("$.errors[0].code").value("REQUIRED"));
		}

		assertState(true, 10);
		disable(TestFixtures.PASSWORD, code).andExpect(status().isNoContent());
	}

	@Test
	void disableRemovesEverything() throws Exception {
		turnOn();

		disable(TestFixtures.PASSWORD, nextCode()).andExpect(status().isNoContent());

		assertThat(rows("user_two_factor")).isZero();
		assertThat(rows("two_factor_backup_code")).isZero();
		assertState(false, 0);
		assertThat(emails.lastTo(EMAIL).subject()).isEqualTo("Two-factor login for Ana Fit Lab is off");
		assertThat(auditReasons()).containsExactly("TWO_FACTOR_ON", "TWO_FACTOR_OFF");
		refresh(session).andExpect(status().isOk());
	}

	@Test
	void disableAcceptsABackupCode() throws Exception {
		String typed = turnOn().get(3).toLowerCase().replace("-", " ").replace('0', 'o').replace('1', 'l');

		disable(TestFixtures.PASSWORD, typed).andExpect(status().isNoContent());

		assertState(false, 0);
	}

	@Test
	void aCodeWorksOnce() throws Exception {
		turnOn();

		newBackupCodes(code()).andExpect(status().isBadRequest()).andExpect(error("INVALID_TWO_FACTOR_CODE"));
		String second = nextCode();
		newBackupCodes(second).andExpect(status().isOk());
		newBackupCodes(second).andExpect(status().isBadRequest()).andExpect(error("INVALID_TWO_FACTOR_CODE"));
		disable(TestFixtures.PASSWORD, nextCode()).andExpect(status().isNoContent());
	}

	/** Still in the accepted window, but older than the code already used. */
	@Test
	void anEarlierCodeFailsAfterALaterOne() throws Exception {
		turnOn();
		String earlier = nextCode();
		newBackupCodes(nextCode()).andExpect(status().isOk());

		newBackupCodes(earlier).andExpect(status().isBadRequest()).andExpect(error("INVALID_TWO_FACTOR_CODE"));
	}

	@Test
	void theSameCodeAtOnceSucceedsOnce() throws Exception {
		turnOn();

		assertThat(atOnce("/admin/two-factor/backup-codes",
				Map.of("password", TestFixtures.PASSWORD, "code", nextCode()))).containsExactly(200, 400);
		assertState(true, 10);
		assertThat(atOnce("/admin/two-factor/disable", Map.of("password", TestFixtures.PASSWORD, "code", nextCode())))
				.containsExactly(204, 409);
		assertThat(auditReasons()).containsExactly("TWO_FACTOR_ON", "TWO_FACTOR_BACKUP_CODES", "TWO_FACTOR_OFF");
	}

	@Test
	void sixthWrongCodeIs429() throws Exception {
		turnOn();
		for (int i = 0; i < 5; i++) {
			newBackupCodes(wrongCode()).andExpect(status().isBadRequest())
					.andExpect(error("INVALID_TWO_FACTOR_CODE"));
		}

		disable(TestFixtures.PASSWORD, wrongCode()).andExpect(status().isTooManyRequests())
				.andExpect(header().exists("Retry-After"));
		disable(TestFixtures.PASSWORD, nextCode()).andExpect(status().isTooManyRequests());
		assertState(true, 10);

		clock.advance(Duration.ofMinutes(15));
		disable(TestFixtures.PASSWORD, code()).andExpect(status().isNoContent());
	}

	@Test
	void rightCodesDoNotCountTowardsTheLimit() throws Exception {
		turnOn();
		for (int i = 0; i < 6; i++) {
			newBackupCodes(nextCode()).andExpect(status().isOk());
		}
	}

	@Test
	void nothingSecretIsStoredOrAudited() throws Exception {
		List<String> secrets = new ArrayList<>();
		secrets.add((String) body(setup(TestFixtures.PASSWORD)).get("secret"));
		secrets.add(code());
		secrets.addAll(backupCodes(confirm(code())));
		secrets.add(nextCode());
		secrets.addAll(backupCodes(newBackupCodes(code())));
		String stored = jdbc.queryForList("SELECT t::text FROM user_two_factor t UNION ALL "
				+ "SELECT t::text FROM two_factor_backup_code t", String.class).toString();
		disable(TestFixtures.PASSWORD, nextCode()).andExpect(status().isNoContent());

		String audited = audit.all().stream().map(row -> String.valueOf(row.details())).toList().toString();
		String mailed = emails.sent().toString();
		assertThat(emails.sent()).hasSize(2);
		for (String secret : secrets) {
			// Ids and timestamps are full of digits, so a 6-digit code could appear there by chance.
			if (secret.length() > 6) {
				assertThat(stored).doesNotContainIgnoringCase(secret).doesNotContainIgnoringCase(secret.replace("-", ""));
			}
			assertThat(audited).doesNotContain(secret);
			assertThat(mailed).doesNotContain(secret);
		}
	}

	/** What sign-in and password reset call. */
	@Test
	void requireCodeAsksOnlyWhenItIsOn() throws Exception {
		transaction.executeWithoutResult(tx -> twoFactor.requireCode(admin, null));
		setup(TestFixtures.PASSWORD).andExpect(status().isOk());
		transaction.executeWithoutResult(tx -> twoFactor.requireCode(admin, null));
		List<String> codes = backupCodes(confirm(code()));

		for (int i = 0; i < 6; i++) {
			assertRequireCodeFails(i % 2 == 0 ? null : " ", "TWO_FACTOR_REQUIRED");
		}
		assertRequireCodeFails(code(), "INVALID_TWO_FACTOR_CODE");
		String next = nextCode();
		transaction.executeWithoutResult(tx -> twoFactor.requireCode(admin, next));
		assertRequireCodeFails(next, "INVALID_TWO_FACTOR_CODE");
		transaction.executeWithoutResult(tx -> twoFactor.requireCode(admin, codes.get(0)));
		assertRequireCodeFails(codes.get(0), "INVALID_TWO_FACTOR_CODE");
		assertState(true, 9);
	}

	private void assertRequireCodeFails(String code, String expected) {
		assertThatExceptionOfType(ApiException.class)
				.isThrownBy(() -> transaction.executeWithoutResult(tx -> twoFactor.requireCode(admin, code)))
				.satisfies(e -> assertThat(e.code()).isEqualTo(expected));
	}

	@Test
	void secretsAreLeftOutOfToString() {
		assertThat(List.of(new TwoFactorSetupRequest("s3cret"), new TwoFactorSetup("s3cret", "s3cret"),
				new TwoFactorConfirmRequest("s3cret", "s3cret"), new TwoFactorActionRequest("s3cret", "s3cret"),
				new BackupCodeList(List.of("s3cret")), new NewTwoFactorKey("s3cret", "s3cret")).toString())
				.doesNotContain("s3cret");
	}

	@ParameterizedTest
	@CsvSource({ "en, turned on, turned off", "ro, pornită, oprită" })
	void theEmailsAreInTheAdminsLanguage(String locale, String on, String off) throws Exception {
		fixtures.setLocale(admin, locale);

		turnOn();
		assertThat(emails.lastTo(EMAIL).body()).contains(admin.getFirstName()).contains(on);
		disable(TestFixtures.PASSWORD, nextCode()).andExpect(status().isNoContent());
		assertThat(emails.lastTo(EMAIL).body()).contains(admin.getFirstName()).contains(off);
	}

	@Test
	void onlyAdmins() throws Exception {
		AppUser coach = fixtures.user(Role.COACH, UserStatus.ACTIVE, "coach@x.test");
		AppUser client = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "client@x.test");
		Map<String, String> body = Map.of("password", TestFixtures.PASSWORD, "code", "123456", "refreshToken", "x");

		for (String path : List.of("/setup", "/confirm", "/backup-codes", "/disable")) {
			as(null, request("/admin/two-factor" + path, body)).andExpect(status().isUnauthorized());
			as(coach, request("/admin/two-factor" + path, body)).andExpect(status().isForbidden());
			as(client, request("/admin/two-factor" + path, body)).andExpect(status().isForbidden());
		}
		as(null, get("/api/v1/admin/two-factor")).andExpect(status().isUnauthorized());
		as(coach, get("/api/v1/admin/two-factor")).andExpect(status().isForbidden());
		as(client, get("/api/v1/admin/two-factor")).andExpect(status().isForbidden());

		assertThat(rows("user_two_factor")).isZero();
	}

}
