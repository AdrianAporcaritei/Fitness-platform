package com.anafitlab.backend.workout.entity;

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
@Table(name = "workout")
public class Workout {

	@Id
	@GeneratedValue(strategy = GenerationType.UUID)
	private UUID id;

	@Column(name = "coach_id", nullable = false)
	private UUID coachId;

	@Column(name = "name", nullable = false)
	private String name;

	@Column(name = "description")
	private String description;

	/** Set only on a booking: the client the workout is scheduled for. Null for library workouts. */
	@Column(name = "client_id")
	private UUID clientId;

	@Column(name = "scheduled_date")
	private LocalDate scheduledDate;

	@Enumerated(EnumType.STRING)
	@Column(name = "status", nullable = false)
	private WorkoutStatus status = WorkoutStatus.PLANNED;

	@CreationTimestamp
	@Column(name = "created_at", nullable = false, updatable = false)
	private Instant createdAt;

	@UpdateTimestamp
	@Column(name = "updated_at", nullable = false)
	private Instant updatedAt;

	@OneToMany(mappedBy = "workout", cascade = CascadeType.ALL, orphanRemoval = true)
	@OrderBy("position")
	private List<WorkoutExercise> exercises = new ArrayList<>();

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

	public UUID getClientId() {
		return clientId;
	}

	public void setClientId(UUID clientId) {
		this.clientId = clientId;
	}

	public LocalDate getScheduledDate() {
		return scheduledDate;
	}

	public void setScheduledDate(LocalDate scheduledDate) {
		this.scheduledDate = scheduledDate;
	}

	public WorkoutStatus getStatus() {
		return status;
	}

	public void setStatus(WorkoutStatus status) {
		this.status = status;
	}

	public Instant getCreatedAt() {
		return createdAt;
	}

	public Instant getUpdatedAt() {
		return updatedAt;
	}

	/**
	 * Marks the workout as changed so the update timestamp moves even when only its children changed.
	 * The value is replaced by Hibernate's {@code @UpdateTimestamp} at flush, like on every entity.
	 */
	public void touch() {
		this.updatedAt = Instant.now();
	}

	public List<WorkoutExercise> getExercises() {
		return exercises;
	}

}
