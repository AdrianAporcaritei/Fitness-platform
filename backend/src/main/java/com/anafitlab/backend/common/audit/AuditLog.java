package com.anafitlab.backend.common.audit;

import java.time.Clock;
import java.util.UUID;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.TransactionDefinition;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionTemplate;
import org.springframework.web.context.request.RequestContextHolder;
import org.springframework.web.context.request.ServletRequestAttributes;

import com.anafitlab.backend.common.security.ClientIp;

/** Records audit entries. Feature services call this; nothing else writes audit_log. */
@Service
public class AuditLog {

	private static final Logger log = LoggerFactory.getLogger(AuditLog.class);

	private final AuditLogWriter writer;

	private final Clock clock;

	private final TransactionTemplate independent;

	AuditLog(AuditLogWriter writer, Clock clock, PlatformTransactionManager transactionManager) {
		this.writer = writer;
		this.clock = clock;
		this.independent = new TransactionTemplate(transactionManager);
		this.independent.setPropagationBehavior(TransactionDefinition.PROPAGATION_REQUIRES_NEW);
	}

	/** Joins the caller's transaction: the entry is committed or rolled back with the change it describes. */
	@Transactional(propagation = Propagation.MANDATORY)
	public void record(UUID actorId, AuditEvent event) {
		writer.insert(actorId, event, currentIp(), clock.instant());
	}

	/**
	 * Own transaction, for events with no business change to join (failed login). A failure is logged and swallowed.
	 * Runs on a separate connection, so it cannot see the caller's uncommitted rows, would block on rows the caller
	 * has locked, and must not be called while the caller's transaction holds a connection (pool starvation).
	 */
	public void recordIndependently(UUID actorId, AuditEvent event) {
		try {
			String ip = currentIp();
			var occurredAt = clock.instant();
			independent.executeWithoutResult(status -> writer.insert(actorId, event, ip, occurredAt));
		}
		catch (RuntimeException e) {
			log.warn("Audit write failed: {} {} ({})", event.action(), event.entityType(), e.getClass().getSimpleName());
		}
	}

	private static String currentIp() {
		if (RequestContextHolder.getRequestAttributes() instanceof ServletRequestAttributes attributes) {
			return ClientIp.of(attributes.getRequest());
		}
		return null;
	}

}
