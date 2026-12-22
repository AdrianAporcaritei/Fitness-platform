package com.anafitlab.backend.messaging.controller;

import java.util.List;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

import com.anafitlab.backend.common.security.CurrentUser;
import com.anafitlab.backend.messaging.dto.ConversationResponse;
import com.anafitlab.backend.messaging.dto.MessagePageResponse;
import com.anafitlab.backend.messaging.dto.MessageResponse;
import com.anafitlab.backend.messaging.dto.SendMessageRequest;
import com.anafitlab.backend.messaging.dto.UnreadMessageCountResponse;
import com.anafitlab.backend.messaging.service.ConversationService;
import com.anafitlab.backend.messaging.service.MessageService;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;

@RestController
@RequestMapping("/conversations")
class ConversationController {

	private final ConversationService conversations;
	private final MessageService messages;

	ConversationController(ConversationService conversations, MessageService messages) {
		this.conversations = conversations;
		this.messages = messages;
	}

	@GetMapping
	List<ConversationResponse> list(CurrentUser current) {
		return conversations.list(current);
	}

	@GetMapping("/unread-count")
	UnreadMessageCountResponse unreadCount(CurrentUser current) {
		return conversations.unreadCount(current);
	}

	@GetMapping("/{conversationId}/messages")
	MessagePageResponse history(CurrentUser current, @PathVariable UUID conversationId,
			@RequestParam(required = false) UUID before,
			@RequestParam(defaultValue = "50") @Min(value = 1, message = "MIN") @Max(value = 100, message = "MAX") int size) {
		return messages.history(conversationId, current, before, size);
	}

	@PostMapping("/{conversationId}/messages")
	@ResponseStatus(HttpStatus.CREATED)
	MessageResponse send(CurrentUser current, @PathVariable UUID conversationId,
			@RequestBody SendMessageRequest request) {
		return messages.send(conversationId, current, request);
	}

	@PostMapping("/{conversationId}/read")
	@ResponseStatus(HttpStatus.NO_CONTENT)
	void markRead(CurrentUser current, @PathVariable UUID conversationId) {
		conversations.markRead(conversationId, current);
	}

}
