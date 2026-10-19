package com.anafitlab.backend.profile.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

@Entity
@Table(name = "client_profile")
public class ClientProfile {

	@Id
	@Column(name = "user_id")
	private UUID userId;

	@Column(name = "birth_date")
	private LocalDate birthDate;

	@Enumerated(EnumType.STRING)
	@Column(name = "sex")
	private Sex sex;

	@Column(name = "height_cm")
	private BigDecimal heightCm;

	@Enumerated(EnumType.STRING)
	@Column(name = "activity_level")
	private ActivityLevel activityLevel;

	@Enumerated(EnumType.STRING)
	@Column(name = "bmr_formula")
	private BmrFormula bmrFormula;

	@Enumerated(EnumType.STRING)
	@Column(name = "dietary_preference")
	private DietaryPreference dietaryPreference;

	@CreationTimestamp
	@Column(name = "created_at", nullable = false, updatable = false)
	private Instant createdAt;

	@UpdateTimestamp
	@Column(name = "updated_at", nullable = false)
	private Instant updatedAt;

	public UUID getUserId() {
		return userId;
	}

	public void setUserId(UUID userId) {
		this.userId = userId;
	}

	public LocalDate getBirthDate() {
		return birthDate;
	}

	public void setBirthDate(LocalDate birthDate) {
		this.birthDate = birthDate;
	}

	public Sex getSex() {
		return sex;
	}

	public void setSex(Sex sex) {
		this.sex = sex;
	}

	public BigDecimal getHeightCm() {
		return heightCm;
	}

	public void setHeightCm(BigDecimal heightCm) {
		this.heightCm = heightCm;
	}

	public ActivityLevel getActivityLevel() {
		return activityLevel;
	}

	public void setActivityLevel(ActivityLevel activityLevel) {
		this.activityLevel = activityLevel;
	}

	public BmrFormula getBmrFormula() {
		return bmrFormula;
	}

	public void setBmrFormula(BmrFormula bmrFormula) {
		this.bmrFormula = bmrFormula;
	}

	public DietaryPreference getDietaryPreference() {
		return dietaryPreference;
	}

	public void setDietaryPreference(DietaryPreference dietaryPreference) {
		this.dietaryPreference = dietaryPreference;
	}

	public Instant getCreatedAt() {
		return createdAt;
	}

	public Instant getUpdatedAt() {
		return updatedAt;
	}

}
