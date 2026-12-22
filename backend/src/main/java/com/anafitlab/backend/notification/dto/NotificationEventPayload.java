package com.anafitlab.backend.notification.dto;

/** A live event pushed on {@code /user/queue/notifications}; {@code type} tells the app which shape it is. */
public sealed interface NotificationEventPayload {

	String type();

	/** A notification was written, or a grouped one came back to the top; sent to its recipient. */
	record Created(String type, NotificationResponse notification, long unreadCount)
			implements NotificationEventPayload {

		public Created(NotificationResponse notification, long unreadCount) {
			this("NOTIFICATION_CREATED", notification, unreadCount);
		}

	}

	/** Some of the user's notifications became read; sent to all of their sessions. */
	record Read(String type, long unreadCount) implements NotificationEventPayload {

		public Read(long unreadCount) {
			this("NOTIFICATIONS_READ", unreadCount);
		}

	}

}
