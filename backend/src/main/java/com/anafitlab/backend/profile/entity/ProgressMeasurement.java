package com.anafitlab.backend.profile.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

@Entity
@Table(name = "progress_measurement")
public class ProgressMeasurement {

	@Id
	@GeneratedValue(strategy = GenerationType.UUID)
	private UUID id;

	@Column(name = "client_id")
	private UUID clientId;

	@Column(name = "measured_on")
	private LocalDate measuredOn;

	@Column(name = "weight_kg")
	private BigDecimal weightKg;

	@Column(name = "body_fat_pct")
	private BigDecimal bodyFatPct;

	@Column(name = "fat_mass_kg")
	private BigDecimal fatMassKg;

	@Column(name = "muscle_mass_pct")
	private BigDecimal musclePct;

	@Column(name = "muscle_mass_kg")
	private BigDecimal muscleMassKg;

	@Column(name = "waist_cm")
	private BigDecimal waistCm;

	@Column(name = "hips_cm")
	private BigDecimal hipsCm;

	@Column(name = "chest_cm")
	private BigDecimal chestCm;

	@Column(name = "arm_cm")
	private BigDecimal armCm;

	@Column(name = "thigh_cm")
	private BigDecimal thighCm;

	@Column(name = "notes")
	private String notes;

	@Column(name = "recorded_by")
	private UUID recordedBy;

	@CreationTimestamp
	@Column(name = "created_at", nullable = false, updatable = false)
	private Instant createdAt;

	@UpdateTimestamp
	@Column(name = "updated_at", nullable = false)
	private Instant updatedAt;

	public UUID getId() {
		return id;
	}

	public UUID getClientId() {
		return clientId;
	}

	public void setClientId(UUID clientId) {
		this.clientId = clientId;
	}

	public LocalDate getMeasuredOn() {
		return measuredOn;
	}

	public void setMeasuredOn(LocalDate measuredOn) {
		this.measuredOn = measuredOn;
	}

	public BigDecimal getWeightKg() {
		return weightKg;
	}

	public void setWeightKg(BigDecimal weightKg) {
		this.weightKg = weightKg;
	}

	public BigDecimal getBodyFatPct() {
		return bodyFatPct;
	}

	public void setBodyFatPct(BigDecimal bodyFatPct) {
		this.bodyFatPct = bodyFatPct;
	}

	public BigDecimal getFatMassKg() {
		return fatMassKg;
	}

	public void setFatMassKg(BigDecimal fatMassKg) {
		this.fatMassKg = fatMassKg;
	}

	public BigDecimal getMusclePct() {
		return musclePct;
	}

	public void setMusclePct(BigDecimal musclePct) {
		this.musclePct = musclePct;
	}

	public BigDecimal getMuscleMassKg() {
		return muscleMassKg;
	}

	public void setMuscleMassKg(BigDecimal muscleMassKg) {
		this.muscleMassKg = muscleMassKg;
	}

	public BigDecimal getWaistCm() {
		return waistCm;
	}

	public void setWaistCm(BigDecimal waistCm) {
		this.waistCm = waistCm;
	}

	public BigDecimal getHipsCm() {
		return hipsCm;
	}

	public void setHipsCm(BigDecimal hipsCm) {
		this.hipsCm = hipsCm;
	}

	public BigDecimal getChestCm() {
		return chestCm;
	}

	public void setChestCm(BigDecimal chestCm) {
		this.chestCm = chestCm;
	}

	public BigDecimal getArmCm() {
		return armCm;
	}

	public void setArmCm(BigDecimal armCm) {
		this.armCm = armCm;
	}

	public BigDecimal getThighCm() {
		return thighCm;
	}

	public void setThighCm(BigDecimal thighCm) {
		this.thighCm = thighCm;
	}

	public String getNotes() {
		return notes;
	}

	public void setNotes(String notes) {
		this.notes = notes;
	}

	public UUID getRecordedBy() {
		return recordedBy;
	}

	public void setRecordedBy(UUID recordedBy) {
		this.recordedBy = recordedBy;
	}

	public Instant getCreatedAt() {
		return createdAt;
	}

	public Instant getUpdatedAt() {
		return updatedAt;
	}

}
