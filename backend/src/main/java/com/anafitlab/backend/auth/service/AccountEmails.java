package com.anafitlab.backend.auth.service;

import java.time.Instant;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.Locale;

import org.springframework.context.ApplicationEventPublisher;
import org.springframework.context.MessageSource;
import org.springframework.stereotype.Component;
import org.springframework.transaction.support.TransactionSynchronizationManager;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.common.AppProperties;
import com.anafitlab.backend.common.mail.OutgoingEmail;

/** Composes localized account emails. Must be called inside a transaction; sending happens after commit. */
@Component
public class AccountEmails {

	private final MessageSource messages;
	private final AppProperties app;
	private final ApplicationEventPublisher events;

	public AccountEmails(MessageSource messages, AppProperties app, ApplicationEventPublisher events) {
		this.messages = messages;
		this.app = app;
		this.events = events;
	}

	public void sendVerification(AppUser user, String rawToken) {
		publish(user, "email.verification", "/verify-email?token=" + rawToken);
	}

	public void sendPasswordReset(AppUser user, String rawToken) {
		publish(user, "email.reset", "/reset-password?token=" + rawToken);
	}

	/** No link and no data: the account no longer exists when this arrives. */
	public void sendAccountDeleted(AppUser user) {
		publish(user, "email.deleted", new Object[] {user.getFirstName()});
	}

	public void sendAccountDeletedByAdmin(AppUser user) {
		publish(user, "email.deletedByAdmin", new Object[] {user.getFirstName()});
	}

	public void sendTwoFactorOn(AppUser user) {
		publish(user, "email.twoFactorOn", new Object[] {user.getFirstName()});
	}

	public void sendTwoFactorOff(AppUser user) {
		publish(user, "email.twoFactorOff", new Object[] {user.getFirstName()});
	}

	/** The right password was entered at that time, but not the second step. */
	public void sendPasswordKnown(AppUser user, Instant at, String ip) {
		String time = DateTimeFormatter.ofPattern("d MMMM, HH:mm", Locale.forLanguageTag(user.getLocale()))
				.format(at.atZone(ZoneId.of(user.getTimezone())));
		publish(user, "email.passwordKnown", new Object[] {user.getFirstName(), time, ip});
	}

	private void publish(AppUser user, String key, String pathAndQuery) {
		String link = app.baseUrlWithoutTrailingSlash() + pathAndQuery;
		publish(user, key, new Object[] {link, user.getFirstName()});
	}

	private void publish(AppUser user, String key, Object[] bodyArguments) {
		if (!TransactionSynchronizationManager.isActualTransactionActive()) {
			throw new IllegalStateException("Account emails must be sent inside a transaction");
		}
		Locale locale = Locale.forLanguageTag(user.getLocale());
		String subject = messages.getMessage(key + ".subject", null, locale);
		String body = messages.getMessage(key + ".body", bodyArguments, locale);
		events.publishEvent(new OutgoingEmail(user.getEmail(), subject, body));
	}

}
