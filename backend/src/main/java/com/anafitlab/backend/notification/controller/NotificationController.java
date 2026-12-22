package com.anafitlab.backend.notification.controller;

import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.notification.dto.NotificationPageResponse;
import com.anafitlab.backend.notification.dto.UnreadNotificationCountResponse;
import com.anafitlab.backend.notification.service.NotificationService;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;

@RestController
@RequestMapping("/notifications")
class NotificationController {

	private final NotificationService notifications;

	NotificationController(NotificationService notifications) {
		this.notifications = notifications;
	}

	@GetMapping
	NotificationPageResponse list(CurrentUser current,
			@RequestParam(defaultValue = "0") @Min(value = 0, message = "MIN") int page,
			@RequestParam(defaultValue = "20") @Min(value = 1, message = "MIN") @Max(value = 50, message = "MAX") int size) {
		return notifications.list(current, page, size);
	}

	@GetMapping("/unread-count")
	UnreadNotificationCountResponse unreadCount(CurrentUser current) {
		return notifications.unreadCount(current);
	}

	@PostMapping("/{id}/read")
	@ResponseStatus(HttpStatus.NO_CONTENT)
	void markRead(CurrentUser current, @PathVariable UUID id) {
		notifications.markRead(current, id);
	}

	@PostMapping("/read-all")
	@ResponseStatus(HttpStatus.NO_CONTENT)
	void markAllRead(CurrentUser current) {
		notifications.markAllRead(current);
	}

}
