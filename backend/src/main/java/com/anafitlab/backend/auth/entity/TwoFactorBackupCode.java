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

@Entity
@Table(name = "two_factor_backup_code")
public class TwoFactorBackupCode {

	@Id
	@GeneratedValue(strategy = GenerationType.UUID)
	private UUID id;

	@Column(name = "user_id")
	private UUID userId;

	@Column(name = "code_hash")
	private String codeHash;

	@Column(name = "used_at")
	private Instant usedAt;

	@CreationTimestamp
	@Column(name = "created_at", nullable = false, updatable = false)
	private Instant createdAt;

	protected TwoFactorBackupCode() {
	}

	public TwoFactorBackupCode(UUID userId, String codeHash) {
		this.userId = userId;
		this.codeHash = codeHash;
	}

	public UUID getId() {
		return id;
	}

	public void setUsedAt(Instant usedAt) {
		this.usedAt = usedAt;
	}

}
