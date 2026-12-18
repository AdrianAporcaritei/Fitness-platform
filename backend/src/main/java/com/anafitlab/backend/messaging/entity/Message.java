package com.anafitlab.backend.messaging.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.Instant;
import java.util.UUID;

/** One chat message. Immutable apart from {@code readAt}; {@code sentAt} comes from the service's Clock. */
@Entity
@Table(name = "message")
public class Message {

	@Id
	@GeneratedValue(strategy = GenerationType.UUID)
	private UUID id;

	@Column(name = "coach_client_id", nullable = false, updatable = false)
	private UUID coachClientId;

	@Column(name = "sender_id", nullable = false, updatable = false)
	private UUID senderId;

	@Column(name = "body", nullable = false, updatable = false)
	private String body;

	@Column(name = "sent_at", nullable = false, updatable = false)
	private Instant sentAt;

	@Column(name = "read_at")
	private Instant readAt;

	protected Message() {
	}

	public Message(UUID coachClientId, UUID senderId, String body, Instant sentAt) {
		this.coachClientId = coachClientId;
		this.senderId = senderId;
		this.body = body;
		this.sentAt = sentAt;
	}

	public UUID getId() {
		return id;
	}

	public UUID getCoachClientId() {
		return coachClientId;
	}

	public UUID getSenderId() {
		return senderId;
	}

	public String getBody() {
		return body;
	}

	public Instant getSentAt() {
		return sentAt;
	}

	public Instant getReadAt() {
		return readAt;
	}

	public void setReadAt(Instant readAt) {
		this.readAt = readAt;
	}

}
