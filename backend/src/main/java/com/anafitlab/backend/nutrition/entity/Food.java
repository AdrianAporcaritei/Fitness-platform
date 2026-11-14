package com.anafitlab.backend.nutrition.entity;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "food")
public class Food {

	@Id
	@GeneratedValue(strategy = GenerationType.UUID)
	private UUID id;

	@Column(name = "name", nullable = false)
	private String name;

	@Column(name = "kcal_100g", nullable = false)
	private BigDecimal kcal100g;

	@Column(name = "protein_100g", nullable = false)
	private BigDecimal protein100g;

	@Column(name = "carbs_100g", nullable = false)
	private BigDecimal carbs100g;

	@Column(name = "fat_100g", nullable = false)
	private BigDecimal fat100g;

	@Column(name = "fibre_100g")
	private BigDecimal fibre100g;

	@Column(name = "portion_name")
	private String portionName;

	@Column(name = "portion_g")
	private BigDecimal portionG;

	@Enumerated(EnumType.STRING)
	@Column(name = "source", nullable = false)
	private FoodSource source;

	@Column(name = "owner_id")
	private UUID ownerId;

	@Column(name = "deleted_at")
	private Instant deletedAt;

	@CreationTimestamp
	@Column(name = "created_at", nullable = false, updatable = false)
	private Instant createdAt;

	@UpdateTimestamp
	@Column(name = "updated_at", nullable = false)
	private Instant updatedAt;

	public UUID getId() {
		return id;
	}

	public String getName() {
		return name;
	}

	public void setName(String name) {
		this.name = name;
	}

	public BigDecimal getKcal100g() {
		return kcal100g;
	}

	public void setKcal100g(BigDecimal kcal100g) {
		this.kcal100g = kcal100g;
	}

	public BigDecimal getProtein100g() {
		return protein100g;
	}

	public void setProtein100g(BigDecimal protein100g) {
		this.protein100g = protein100g;
	}

	public BigDecimal getCarbs100g() {
		return carbs100g;
	}

	public void setCarbs100g(BigDecimal carbs100g) {
		this.carbs100g = carbs100g;
	}

	public BigDecimal getFat100g() {
		return fat100g;
	}

	public void setFat100g(BigDecimal fat100g) {
		this.fat100g = fat100g;
	}

	public BigDecimal getFibre100g() {
		return fibre100g;
	}

	public void setFibre100g(BigDecimal fibre100g) {
		this.fibre100g = fibre100g;
	}

	public String getPortionName() {
		return portionName;
	}

	public void setPortionName(String portionName) {
		this.portionName = portionName;
	}

	public BigDecimal getPortionG() {
		return portionG;
	}

	public void setPortionG(BigDecimal portionG) {
		this.portionG = portionG;
	}

	public FoodSource getSource() {
		return source;
	}

	public void setSource(FoodSource source) {
		this.source = source;
	}

	public UUID getOwnerId() {
		return ownerId;
	}

	public void setOwnerId(UUID ownerId) {
		this.ownerId = ownerId;
	}

	public Instant getDeletedAt() {
		return deletedAt;
	}

	public void setDeletedAt(Instant deletedAt) {
		this.deletedAt = deletedAt;
	}

	public Instant getCreatedAt() {
		return createdAt;
	}

	public Instant getUpdatedAt() {
		return updatedAt;
	}

}
