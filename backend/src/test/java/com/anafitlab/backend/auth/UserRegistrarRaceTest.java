package com.anafitlab.backend.auth;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.anyString;
import static org.mockito.Mockito.doReturn;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.system.CapturedOutput;
import org.springframework.boot.test.system.OutputCaptureExtension;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.bean.override.mockito.MockitoSpyBean;
import org.springframework.transaction.support.TransactionTemplate;

import com.anafitlab.backend.auth.dto.ChangeEmailRequest;
import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.auth.repository.AppUserRepository;
import com.anafitlab.backend.auth.service.EmailChangeService;
import com.anafitlab.backend.auth.service.NewUser;
import com.anafitlab.backend.auth.service.UserRegistrar;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.RecordingEmailSender;
import com.anafitlab.backend.support.TestFixtures;

@ExtendWith(OutputCaptureExtension.class)
class UserRegistrarRaceTest extends IntegrationTestBase {

	@Autowired
	UserRegistrar registrar;

	@Autowired
	TransactionTemplate tx;

	@Autowired
	JdbcTemplate jdbc;

	@Autowired
	EmailChangeService emailChanges;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	RecordingEmailSender emails;

	@MockitoSpyBean
	AppUserRepository users;

	@Test
	void uniqueViolationOnFlushMapsToEmailTaken() {
		jdbc.update("""
				INSERT INTO app_user (id, email, password_hash, role, first_name, last_name, locale, timezone, status)
				VALUES (gen_random_uuid(), 'race@x.test', 'x', 'COACH', 'R', 'R', 'en', 'UTC', 'PENDING')""");
		// a concurrent signup committed after our existsByEmail check
		doReturn(false).when(users).existsByEmail(anyString());
		NewUser fields = new NewUser("race@x.test", "correct-horse-1", "A", "B", "en", "Europe/Bucharest");

		assertThatThrownBy(() -> tx.executeWithoutResult(s -> registrar.register(Role.COACH, fields)))
				.isInstanceOfSatisfying(ApiException.class, e -> assertThat(e.code()).isEqualTo("EMAIL_TAKEN"));
	}

	@Test
	void uniqueViolationOnConfirmingAnEmailChangeMapsToEmailTaken(CapturedOutput output) {
		AppUser user = fixtures.user(Role.COACH, UserStatus.ACTIVE, "old@x.test");
		emailChanges.request(new CurrentUser(user.getId(), Role.COACH),
				new ChangeEmailRequest("race@x.test", TestFixtures.PASSWORD));
		String token = emails.extractToken(emails.lastTo("race@x.test"));
		fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "race@x.test");
		// a signup committed after our existsByEmail check
		doReturn(false).when(users).existsByEmail(anyString());

		assertThatThrownBy(() -> emailChanges.confirm(token))
				.isInstanceOfSatisfying(ApiException.class, e -> assertThat(e.code()).isEqualTo("EMAIL_TAKEN"));

		assertThat(jdbc.queryForObject("SELECT email FROM app_user WHERE id = ?", String.class, user.getId()))
				.isEqualTo("old@x.test");
		assertThat(jdbc.queryForObject("SELECT count(*) FROM user_action_token WHERE used_at IS NULL", Integer.class))
				.isOne();
		// PostgreSQL names the address in the error detail, which must not reach the log
		assertThat(output).contains("uq_app_user_email").doesNotContain("race@x.test");
	}

}
