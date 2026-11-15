package com.anafitlab.backend.nutrition.entity;

import java.time.Instant;
import java.time.LocalDate;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.UpdateTimestamp;

import jakarta.persistence.CascadeType;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.OneToMany;
import jakarta.persistence.OrderBy;
import jakarta.persistence.Table;

@Entity
@Table(name = "meal_plan")
public class MealPlan {

	@Id
	@GeneratedValue(strategy = GenerationType.UUID)
	private UUID id;

	@Column(name = "coach_id", nullable = false)
	private UUID coachId;

	@Column(name = "name", nullable = false)
	private String name;

	@Column(name = "description")
	private String description;

	@Column(name = "cycle_days", nullable = false)
	private int cycleDays;

	@Column(name = "client_id")
	private UUID clientId;

	@Column(name = "source_template_id")
	private UUID sourceTemplateId;

	@Column(name = "start_date")
	private LocalDate startDate;

	@Column(name = "length_days")
	private Integer lengthDays;

	@Enumerated(EnumType.STRING)
	@Column(name = "status")
	private MealPlanStatus status;

	@Column(name = "ended_at")
	private Instant endedAt;

	@CreationTimestamp
	@Column(name = "created_at", nullable = false, updatable = false)
	private Instant createdAt;

	@UpdateTimestamp
	@Column(name = "updated_at", nullable = false)
	private Instant updatedAt;

	@OneToMany(mappedBy = "mealPlan", cascade = CascadeType.ALL, orphanRemoval = true)
	@OrderBy("dayIndex")
	private List<MealPlanDay> days = new ArrayList<>();

	public UUID getId() {
		return id;
	}

	public UUID getCoachId() {
		return coachId;
	}

	public void setCoachId(UUID coachId) {
		this.coachId = coachId;
	}

	public String getName() {
		return name;
	}

	public void setName(String name) {
		this.name = name;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public int getCycleDays() {
		return cycleDays;
	}

	public void setCycleDays(int cycleDays) {
		this.cycleDays = cycleDays;
	}

	public UUID getClientId() {
		return clientId;
	}

	public void setClientId(UUID clientId) {
		this.clientId = clientId;
	}

	public UUID getSourceTemplateId() {
		return sourceTemplateId;
	}

	public void setSourceTemplateId(UUID sourceTemplateId) {
		this.sourceTemplateId = sourceTemplateId;
	}

	public LocalDate getStartDate() {
		return startDate;
	}

	public void setStartDate(LocalDate startDate) {
		this.startDate = startDate;
	}

	public Integer getLengthDays() {
		return lengthDays;
	}

	public void setLengthDays(Integer lengthDays) {
		this.lengthDays = lengthDays;
	}

	public MealPlanStatus getStatus() {
		return status;
	}

	public void setStatus(MealPlanStatus status) {
		this.status = status;
	}

	public Instant getEndedAt() {
		return endedAt;
	}

	public void setEndedAt(Instant endedAt) {
		this.endedAt = endedAt;
	}

	public Instant getCreatedAt() {
		return createdAt;
	}

	public Instant getUpdatedAt() {
		return updatedAt;
	}

	public void setUpdatedAt(Instant updatedAt) {
		this.updatedAt = updatedAt;
	}

	public List<MealPlanDay> getDays() {
		return days;
	}

	/**
	 * Marks the plan as changed so the update timestamp moves even when only its days changed.
	 * The value is replaced by Hibernate's {@code @UpdateTimestamp} at flush.
	 */
	public void touch(Instant now) {
		this.updatedAt = now;
	}

}
