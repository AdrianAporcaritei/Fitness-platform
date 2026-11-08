package com.anafitlab.backend.workout.entity;

import java.time.Instant;
import java.util.UUID;

import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

/** A client's rating of one of their completed workouts (one per workout). */
@Entity
@Table(name = "feedback")
public class Feedback {

	@Id
	@GeneratedValue(strategy = GenerationType.UUID)
	private UUID id;

	@Column(name = "workout_id", nullable = false, updatable = false)
	private UUID workoutId;

	@Column(name = "client_id", nullable = false, updatable = false)
	private UUID clientId;

	@Column(name = "coach_id", nullable = false, updatable = false)
	private UUID coachId;

	@JdbcTypeCode(SqlTypes.SMALLINT)
	@Column(name = "rating", nullable = false)
	private int rating;

	@Column(name = "comment")
	private String comment;

	@Column(name = "created_at", nullable = false, updatable = false)
	private Instant createdAt;

	protected Feedback() {
	}

	public Feedback(UUID workoutId, UUID clientId, UUID coachId, int rating, Instant createdAt) {
		this.workoutId = workoutId;
		this.clientId = clientId;
		this.coachId = coachId;
		this.rating = rating;
		this.createdAt = createdAt;
	}

	public UUID getId() {
		return id;
	}

	public UUID getWorkoutId() {
		return workoutId;
	}

	public UUID getClientId() {
		return clientId;
	}

	public UUID getCoachId() {
		return coachId;
	}

	public int getRating() {
		return rating;
	}

	public String getComment() {
		return comment;
	}

	public void setComment(String comment) {
		this.comment = comment;
	}

	public Instant getCreatedAt() {
		return createdAt;
	}

}
