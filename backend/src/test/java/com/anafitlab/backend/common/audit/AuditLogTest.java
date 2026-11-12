package com.anafitlab.backend.common.audit;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.util.List;
import java.util.Map;
import java.util.UUID;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.IllegalTransactionStateException;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.support.TransactionTemplate;
import org.springframework.web.context.request.RequestContextHolder;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.support.AuditRows;
import com.anafitlab.backend.support.AuditRows.AuditRow;
import com.anafitlab.backend.support.IntegrationTestBase;
import com.anafitlab.backend.support.TestFixtures;
import com.anafitlab.backend.support.TestSupportConfig;

class AuditLogTest extends IntegrationTestBase {

	@Autowired
	AuditLog auditLog;

	@Autowired
	AuditRows auditRows;

	@Autowired
	TestFixtures fixtures;

	@Autowired
	PlatformTransactionManager txManager;

	@Autowired
	JdbcTemplate jdbc;

	private AuditEvent goalUpdate(UUID entityId, UUID subject) {
		return AuditEvent.updated(AuditEntityType.GOAL, entityId, subject, List.of("status"));
	}

	@Test
	void recordRequiresTransaction() {
		assertThatThrownBy(() -> auditLog.record(UUID.randomUUID(), goalUpdate(UUID.randomUUID(), null)))
			.isInstanceOf(IllegalTransactionStateException.class);
		assertThat(auditRows.all()).isEmpty();
	}

	@Test
	void recordJoinsTransaction() {
		AppUser actor = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "a@x.ro");
		UUID goal = UUID.randomUUID();
		// @AutoConfigureMockMvc binds a mock request (127.0.0.1) to the test thread; this test wants none
		RequestContextHolder.resetRequestAttributes();
		TransactionTemplate tx = new TransactionTemplate(txManager);

		tx.executeWithoutResult(status -> {
			auditLog.record(actor.getId(), goalUpdate(goal, actor.getId()));
			status.setRollbackOnly();
		});
		assertThat(auditRows.all()).isEmpty();

		tx.executeWithoutResult(status -> auditLog.record(actor.getId(), goalUpdate(goal, actor.getId())));
		List<AuditRow> rows = auditRows.all();
		assertThat(rows).hasSize(1);
		AuditRow row = rows.get(0);
		assertThat(row.actorUserId()).isEqualTo(actor.getId());
		assertThat(row.action()).isEqualTo("UPDATE");
		assertThat(row.entityType()).isEqualTo("goal");
		assertThat(row.entityId()).isEqualTo(goal);
		assertThat(row.subjectUserId()).isEqualTo(actor.getId());
		assertThat(row.details()).isEqualTo(Map.of("fields", List.of("status")));
		assertThat(row.occurredAt()).isEqualTo(TestSupportConfig.START);
		assertThat(row.ip()).isNull();
	}

	@Test
	void independentRowSurvivesRollback() {
		AppUser actor = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "a@x.ro");
		new TransactionTemplate(txManager).executeWithoutResult(status -> {
			auditLog.recordIndependently(actor.getId(),
					AuditEvent.created(AuditEntityType.GOAL, UUID.randomUUID(), actor.getId()));
			status.setRollbackOnly();
		});
		assertThat(auditRows.all()).hasSize(1);
	}

	@Test
	void independentFailureIsSwallowed() {
		assertThatCode(() -> auditLog.recordIndependently(UUID.randomUUID(),
				AuditEvent.created(AuditEntityType.GOAL, UUID.randomUUID(), null)))
			.doesNotThrowAnyException();
		assertThat(auditRows.all()).isEmpty();
	}

	@Test
	void deletingUserKeepsRowsWithoutLink() {
		AppUser a = fixtures.user(Role.COACH, UserStatus.ACTIVE, "a@x.ro");
		AppUser b = fixtures.user(Role.CLIENT, UserStatus.ACTIVE, "b@x.ro");
		auditLog.recordIndependently(a.getId(), AuditEvent.created(AuditEntityType.GOAL, UUID.randomUUID(), b.getId()));
		assertThat(auditRows.all()).hasSize(1);

		fixtures.delete(a);
		fixtures.delete(b);

		List<AuditRow> rows = auditRows.all();
		assertThat(rows).hasSize(1);
		assertThat(rows.get(0).actorUserId()).isNull();
		assertThat(rows.get(0).subjectUserId()).isNull();
	}

}
