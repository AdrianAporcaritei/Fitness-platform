package com.anafitlab.backend.workout.entity;

import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;

import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.annotations.UpdateTimestamp;
import org.hibernate.type.SqlTypes;

import com.anafitlab.backend.workout.util.PlanDays;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

@Entity
@Table(name = "workout_plan")
public class WorkoutPlan {

	@Id
	@GeneratedValue(strategy = GenerationType.UUID)
	private UUID id;

	@Column(name = "coach_id", nullable = false)
	private UUID coachId;

	@Column(name = "name", nullable = false)
	private String name;

	@Column(name = "description")
	private String description;

	@JdbcTypeCode(SqlTypes.SMALLINT)
	@Column(name = "weeks", nullable = false)
	private int weeks = 1;

	/** Null on a template; the client a plan was assigned to otherwise. */
	@Column(name = "client_id")
	private UUID clientId;

	@Column(name = "source_template_id")
	private UUID sourceTemplateId;

	@Column(name = "start_date")
	private LocalDate startDate;

	@Enumerated(EnumType.STRING)
	@Column(name = "status")
	private WorkoutPlanStatus status;

	@Column(name = "ended_at")
	private Instant endedAt;

	@CreationTimestamp
	@Column(name = "created_at", nullable = false, updatable = false)
	private Instant createdAt;

	@UpdateTimestamp
	@Column(name = "updated_at", nullable = false)
	private Instant updatedAt;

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

	public int getWeeks() {
		return weeks;
	}

	public void setWeeks(int weeks) {
		this.weeks = weeks;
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

	public WorkoutPlanStatus getStatus() {
		return status;
	}

	public void setStatus(WorkoutPlanStatus status) {
		this.status = status;
	}

	public Instant getEndedAt() {
		return endedAt;
	}

	public void setEndedAt(Instant endedAt) {
		this.endedAt = endedAt;
	}

	public boolean isTemplate() {
		return clientId == null;
	}

	public boolean isEnded() {
		return status == WorkoutPlanStatus.ENDED;
	}

	/** The last day of a client plan; null on a template. */
	public LocalDate endDate() {
		return startDate == null ? null : PlanDays.endDate(startDate, weeks);
	}

	public Instant getCreatedAt() {
		return createdAt;
	}

	public Instant getUpdatedAt() {
		return updatedAt;
	}

	/**
	 * Marks the plan as changed so the update timestamp moves even when only its workouts changed.
	 * The value is replaced by Hibernate's {@code @UpdateTimestamp} at flush, like on every entity.
	 */
	public void touch() {
		this.updatedAt = Instant.now();
	}

}
