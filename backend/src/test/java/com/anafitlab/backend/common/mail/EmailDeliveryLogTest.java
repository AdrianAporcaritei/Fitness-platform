package com.anafitlab.backend.common.mail;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.Map;

import org.eclipse.angus.mail.smtp.SMTPAddressFailedException;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.springframework.boot.test.system.CapturedOutput;
import org.springframework.boot.test.system.OutputCaptureExtension;
import org.springframework.core.task.TaskRejectedException;
import org.springframework.mail.MailSendException;

import jakarta.mail.SendFailedException;
import jakarta.mail.internet.InternetAddress;

/** What a failed delivery logs: enough to tell why, never the address (SMTP errors quote it). */
@ExtendWith(OutputCaptureExtension.class)
class EmailDeliveryLogTest {

	private static final String ADDRESS = "typed@x.test";
	private static final OutgoingEmail EMAIL = new OutgoingEmail(ADDRESS, "subject", "token=secret");

	private static EmailDispatcher synchronous() {
		return new EmailDispatcher(new MailProperties("no-reply@app.test", true));
	}

	private static void deliver(RuntimeException failure) {
		new EmailDeliveryListener(email -> {
			throw failure;
		}, synchronous()).onEmail(EMAIL);
	}

	private static void assertNothingPrivate(CapturedOutput output) {
		assertThat(output).doesNotContain(ADDRESS).doesNotContain("secret");
	}

	@Test
	void logsTheTypesOfAFailureAndItsCausesWithoutTheAddress(CapturedOutput output) {
		deliver(new IllegalStateException("cannot send to " + ADDRESS,
				new IllegalArgumentException("550 <" + ADDRESS + "> unknown")));
		assertThat(output).contains("Failed to send an email")
			.contains("IllegalStateException", "IllegalArgumentException");
		assertNothingPrivate(output);
	}

	/** Spring keeps the failure of each message beside the cause, not in it. */
	@Test
	void logsTheSmtpStatusOfARejectedAddress(CapturedOutput output) throws Exception {
		var rejected = new SMTPAddressFailedException(new InternetAddress(ADDRESS), "RCPT TO:<" + ADDRESS + ">", 550,
				"550 <" + ADDRESS + "> unknown");
		var failed = new SendFailedException("Invalid Addresses " + ADDRESS, rejected);
		deliver(new MailSendException(Map.of(new Object(), failed)));
		assertThat(output).contains("MailSendException", "SendFailedException", "SMTPAddressFailedException (550)");
		assertNothingPrivate(output);
	}

	@Test
	void logsAnEmailThatCouldNotBeQueuedWithoutTheAddress(CapturedOutput output) {
		EmailDispatcher full = new EmailDispatcher(new MailProperties("no-reply@app.test", true)) {
			@Override
			public void dispatch(Runnable task) {
				throw new TaskRejectedException("queue full for " + ADDRESS);
			}
		};
		new EmailDeliveryListener(email -> {
		}, full).onEmail(EMAIL);
		assertThat(output).contains("Could not queue an email").contains("TaskRejectedException");
		assertNothingPrivate(output);
	}

}
