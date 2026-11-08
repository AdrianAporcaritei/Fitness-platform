package com.anafitlab.backend.workout.entity;

import java.time.Instant;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.annotations.UpdateTimestamp;
import org.hibernate.type.SqlTypes;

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
import jakarta.persistence.PrePersist;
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

	/** Client wall-clock start time of a booking; null means "any time". Set together with durationMinutes. */
	@Column(name = "start_time")
	private LocalTime startTime;

	@JdbcTypeCode(SqlTypes.SMALLINT)
	@Column(name = "duration_minutes")
	private Integer durationMinutes;

	@Enumerated(EnumType.STRING)
	@Column(name = "status", nullable = false)
	private WorkoutStatus status = WorkoutStatus.PLANNED;

	@Column(name = "created_at", nullable = false)
	private Instant createdAt;

	@UpdateTimestamp
	@Column(name = "updated_at", nullable = false)
	private Instant updatedAt;

	@Column(name = "started_at")
	private Instant startedAt;

	@Column(name = "completed_at")
	private Instant completedAt;

	@Column(name = "client_notes")
	private String clientNotes;

	@JdbcTypeCode(SqlTypes.SMALLINT)
	@Column(name = "perceived_exertion")
	private Integer perceivedExertion;

	/** Set only on a plan workout (a copy inside a workout plan). Null for library workouts and bookings. */
	@Column(name = "workout_plan_id")
	private UUID workoutPlanId;

	/** Day of the plan (0-based) of a plan workout; set together with workoutPlanId. */
	@Column(name = "day_index")
	private Integer dayIndex;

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

	public LocalTime getStartTime() {
		return startTime;
	}

	public void setStartTime(LocalTime startTime) {
		this.startTime = startTime;
	}

	public Integer getDurationMinutes() {
		return durationMinutes;
	}

	public void setDurationMinutes(Integer durationMinutes) {
		this.durationMinutes = durationMinutes;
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

	/** Plan code sets this to give copies distinct, ordered timestamps; otherwise it is "now" at insert. */
	public void setCreatedAt(Instant createdAt) {
		this.createdAt = createdAt;
	}

	@PrePersist
	void onCreate() {
		if (createdAt == null) {
			createdAt = Instant.now();
		}
	}

	public UUID getWorkoutPlanId() {
		return workoutPlanId;
	}

	public void setWorkoutPlanId(UUID workoutPlanId) {
		this.workoutPlanId = workoutPlanId;
	}

	public Integer getDayIndex() {
		return dayIndex;
	}

	public void setDayIndex(Integer dayIndex) {
		this.dayIndex = dayIndex;
	}

	public Instant getStartedAt() {
		return startedAt;
	}

	public void setStartedAt(Instant startedAt) {
		this.startedAt = startedAt;
	}

	public Instant getCompletedAt() {
		return completedAt;
	}

	public void setCompletedAt(Instant completedAt) {
		this.completedAt = completedAt;
	}

	public String getClientNotes() {
		return clientNotes;
	}

	public void setClientNotes(String clientNotes) {
		this.clientNotes = clientNotes;
	}

	public Integer getPerceivedExertion() {
		return perceivedExertion;
	}

	public void setPerceivedExertion(Integer perceivedExertion) {
		this.perceivedExertion = perceivedExertion;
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
