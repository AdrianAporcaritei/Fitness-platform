package com.anafitlab.backend.auth.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.Instant;
import java.util.UUID;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

/** Created by {@code UserTwoFactorRepository.startSetup}; applies to sign-in only once {@code enabledAt} is set. */
@Entity
@Table(name = "user_two_factor")
public class UserTwoFactor {

	@Id
	@GeneratedValue(strategy = GenerationType.UUID)
	private UUID id;

	@Column(name = "user_id")
	private UUID userId;

	@Column(name = "secret_encrypted")
	private String secretEncrypted;

	@Column(name = "enabled_at")
	private Instant enabledAt;

	@Column(name = "last_used_step")
	private Long lastUsedStep;

	@CreationTimestamp
	@Column(name = "created_at", nullable = false, updatable = false)
	private Instant createdAt;

	@UpdateTimestamp
	@Column(name = "updated_at", nullable = false)
	private Instant updatedAt;

	public UUID getId() {
		return id;
	}

	public UUID getUserId() {
		return userId;
	}

	public String getSecretEncrypted() {
		return secretEncrypted;
	}

	public boolean isEnabled() {
		return enabledAt != null;
	}

	public void setEnabledAt(Instant enabledAt) {
		this.enabledAt = enabledAt;
	}

	/** The period of the last accepted authenticator code; only a later one is accepted. */
	public Long getLastUsedStep() {
		return lastUsedStep;
	}

	public void setLastUsedStep(Long lastUsedStep) {
		this.lastUsedStep = lastUsedStep;
	}

}
