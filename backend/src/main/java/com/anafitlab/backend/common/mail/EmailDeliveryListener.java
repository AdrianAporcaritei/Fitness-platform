package com.anafitlab.backend.common.mail;

import java.util.ArrayList;
import java.util.List;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.mail.MailSendException;
import org.springframework.stereotype.Component;
import org.springframework.transaction.event.TransactionPhase;
import org.springframework.transaction.event.TransactionalEventListener;

/**
 * Sends emails once the transaction that wrote them has committed. A failure is logged by type only: the recipient may
 * be an address someone just typed, and SMTP errors quote it in their messages.
 */
@Component
public class EmailDeliveryListener {

	private static final Logger log = LoggerFactory.getLogger(EmailDeliveryListener.class);

	private static final int MAX_CAUSES = 10;

	/** An SMTP reply starts with its status; nothing after it may be logged. */
	private static final Pattern SMTP_STATUS = Pattern.compile("^([45]\\d\\d)[ -]");

	private final EmailSender sender;
	private final EmailDispatcher dispatcher;

	public EmailDeliveryListener(EmailSender sender, EmailDispatcher dispatcher) {
		this.sender = sender;
		this.dispatcher = dispatcher;
	}

	@TransactionalEventListener(phase = TransactionPhase.AFTER_COMMIT)
	public void onEmail(OutgoingEmail email) {
		try {
			dispatcher.dispatch(() -> deliver(email));
		}
		catch (RuntimeException e) {
			log.warn("Could not queue an email: {}", describe(e));
		}
	}

	private void deliver(OutgoingEmail email) {
		try {
			sender.send(email);
		}
		catch (RuntimeException e) {
			log.warn("Failed to send an email: {}", describe(e));
		}
	}

	/** The exception types from the outermost to the root cause, with the SMTP status where there is one. */
	private static String describe(Throwable failure) {
		List<String> types = new ArrayList<>();
		for (Throwable t = failure; t != null && types.size() < MAX_CAUSES; t = next(t)) {
			types.add(t.getClass().getName() + smtpStatus(t));
		}
		return String.join(" <- ", types);
	}

	/** Spring keeps the failure of a rejected message beside the cause. One email is sent at a time, so there is one. */
	private static Throwable next(Throwable t) {
		if (t instanceof MailSendException e && e.getMessageExceptions().length > 0) {
			return e.getMessageExceptions()[0];
		}
		return t.getCause();
	}

	private static String smtpStatus(Throwable t) {
		Matcher reply = SMTP_STATUS.matcher(t.getMessage() == null ? "" : t.getMessage());
		return reply.find() ? " (" + reply.group(1) + ")" : "";
	}

}
