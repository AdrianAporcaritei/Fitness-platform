package com.anafitlab.backend.auth.service;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Comparator;
import java.util.List;
import java.util.UUID;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.support.TransactionTemplate;

import com.anafitlab.backend.auth.repository.AppUserRepository;
import com.anafitlab.backend.auth.repository.UnfinishedSignInQueries;
import com.anafitlab.backend.auth.repository.UnfinishedSignInQueries.UnfinishedSignIn;

/**
 * Warns the owner of an account with two-factor login when someone entered the right password but never completed the
 * second step (decision #64). The owner's own sign-in starts the same way, so the email waits until the sign-in could
 * have been completed from the same address.
 */
@Component
public class PasswordWarnings {

	private static final Logger log = LoggerFactory.getLogger(PasswordWarnings.class);

	private static final Duration TIME_TO_FINISH = Duration.ofMinutes(10);

	private static final Duration BETWEEN_WARNINGS = Duration.ofHours(24);

	private final UnfinishedSignInQueries signIns;
	private final AppUserRepository users;
	private final AccountEmails emails;
	private final Clock clock;
	private final TransactionTemplate transaction;

	PasswordWarnings(UnfinishedSignInQueries signIns, AppUserRepository users, AccountEmails emails, Clock clock,
			PlatformTransactionManager transactionManager) {
		this.signIns = signIns;
		this.users = users;
		this.emails = emails;
		this.clock = clock;
		this.transaction = new TransactionTemplate(transactionManager);
	}

	/** Call it after the rejected sign-in has rolled back. */
	void signInStopped(UUID userId, String ip) {
		signIns.add(userId, ip, clock.instant());
	}

	void signInCompleted(UUID userId, String ip) {
		signIns.delete(userId, ip);
	}

	/** The old password no longer works, and the new one gets its own warning. */
	void passwordChanged(UUID userId) {
		signIns.deleteAll(userId);
		signIns.clearWarned(userId);
	}

	@Scheduled(fixedDelay = 60_000)
	public void run() {
		Instant now = clock.instant();
		for (UUID userId : signIns.usersWithAnyUntil(now.minus(TIME_TO_FINISH))) {
			try {
				transaction.executeWithoutResult(status -> warn(userId, now));
			}
			catch (RuntimeException e) {
				log.error("Could not send the password warning for user {}", userId, e);
			}
		}
	}

	/** The user is locked first, like at sign-in, so a sign-in being completed right now is not reported. */
	private void warn(UUID userId, Instant now) {
		users.lockRow(userId);
		List<UnfinishedSignIn> due = signIns.takeUntil(userId, now.minus(TIME_TO_FINISH));
		if (due.isEmpty() || !signIns.markWarned(userId, now, now.minus(BETWEEN_WARNINGS))) {
			return;
		}
		UnfinishedSignIn first = due.stream().min(Comparator.comparing(UnfinishedSignIn::startedAt)).orElseThrow();
		users.findById(userId).ifPresent(user -> emails.sendPasswordKnown(user, first.startedAt(), first.ip()));
	}

}
