package com.anafitlab.backend.nutrition.entity;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

/** A client's daily kcal and macro target, valid from a day until a later target replaces it. */
@Entity
@Table(name = "nutrition_target")
public class NutritionTarget {

	@Id
	@GeneratedValue(strategy = GenerationType.UUID)
	private UUID id;

	@Column(name = "client_id", nullable = false)
	private UUID clientId;

	@Column(name = "valid_from", nullable = false)
	private LocalDate validFrom;

	@Column(name = "valid_to")
	private LocalDate validTo;

	@Column(name = "kcal", nullable = false)
	private int kcal;

	@Column(name = "protein_g", nullable = false)
	private BigDecimal proteinG;

	@Column(name = "carbs_g", nullable = false)
	private BigDecimal carbsG;

	@Column(name = "fat_g", nullable = false)
	private BigDecimal fatG;

	@Enumerated(EnumType.STRING)
	@Column(name = "origin", nullable = false)
	private TargetOrigin origin;

	@Column(name = "set_by")
	private UUID setBy;

	@Column(name = "created_at", nullable = false)
	private Instant createdAt;

	public UUID getId() {
		return id;
	}

	public UUID getClientId() {
		return clientId;
	}

	public void setClientId(UUID clientId) {
		this.clientId = clientId;
	}

	public LocalDate getValidFrom() {
		return validFrom;
	}

	public void setValidFrom(LocalDate validFrom) {
		this.validFrom = validFrom;
	}

	public LocalDate getValidTo() {
		return validTo;
	}

	public void setValidTo(LocalDate validTo) {
		this.validTo = validTo;
	}

	public int getKcal() {
		return kcal;
	}

	public void setKcal(int kcal) {
		this.kcal = kcal;
	}

	public BigDecimal getProteinG() {
		return proteinG;
	}

	public void setProteinG(BigDecimal proteinG) {
		this.proteinG = proteinG;
	}

	public BigDecimal getCarbsG() {
		return carbsG;
	}

	public void setCarbsG(BigDecimal carbsG) {
		this.carbsG = carbsG;
	}

	public BigDecimal getFatG() {
		return fatG;
	}

	public void setFatG(BigDecimal fatG) {
		this.fatG = fatG;
	}

	public TargetOrigin getOrigin() {
		return origin;
	}

	public void setOrigin(TargetOrigin origin) {
		this.origin = origin;
	}

	public UUID getSetBy() {
		return setBy;
	}

	public void setSetBy(UUID setBy) {
		this.setBy = setBy;
	}

	public Instant getCreatedAt() {
		return createdAt;
	}

	public void setCreatedAt(Instant createdAt) {
		this.createdAt = createdAt;
	}

}
