package com.anafitlab.backend.workout.entity;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;

@Entity
@Table(name = "workout_set")
public class WorkoutSet {

	@Id
	@GeneratedValue(strategy = GenerationType.UUID)
	private UUID id;

	@ManyToOne(fetch = FetchType.LAZY, optional = false)
	@JoinColumn(name = "workout_exercise_id", nullable = false)
	private WorkoutExercise workoutExercise;

	@Column(name = "set_number", nullable = false)
	private int setNumber;

	@Enumerated(EnumType.STRING)
	@Column(name = "set_type", nullable = false)
	private SetType setType;

	@Column(name = "planned_reps", nullable = false)
	private int plannedReps;

	@Column(name = "planned_weight_kg", precision = 6, scale = 2)
	private BigDecimal plannedWeightKg;

	@Column(name = "planned_rpe", precision = 3, scale = 1)
	private BigDecimal plannedRpe;

	@Column(name = "actual_reps")
	private Integer actualReps;

	@Column(name = "actual_weight_kg", precision = 6, scale = 2)
	private BigDecimal actualWeightKg;

	@Column(name = "actual_rpe", precision = 3, scale = 1)
	private BigDecimal actualRpe;

	@Column(name = "completed_at")
	private Instant completedAt;

	public UUID getId() {
		return id;
	}

	public WorkoutExercise getWorkoutExercise() {
		return workoutExercise;
	}

	public void setWorkoutExercise(WorkoutExercise workoutExercise) {
		this.workoutExercise = workoutExercise;
	}

	public int getSetNumber() {
		return setNumber;
	}

	public void setSetNumber(int setNumber) {
		this.setNumber = setNumber;
	}

	public SetType getSetType() {
		return setType;
	}

	public void setSetType(SetType setType) {
		this.setType = setType;
	}

	public int getPlannedReps() {
		return plannedReps;
	}

	public void setPlannedReps(int plannedReps) {
		this.plannedReps = plannedReps;
	}

	public BigDecimal getPlannedWeightKg() {
		return plannedWeightKg;
	}

	public void setPlannedWeightKg(BigDecimal plannedWeightKg) {
		this.plannedWeightKg = plannedWeightKg;
	}

	public BigDecimal getPlannedRpe() {
		return plannedRpe;
	}

	public void setPlannedRpe(BigDecimal plannedRpe) {
		this.plannedRpe = plannedRpe;
	}

	public Integer getActualReps() {
		return actualReps;
	}

	public void setActualReps(Integer actualReps) {
		this.actualReps = actualReps;
	}

	public BigDecimal getActualWeightKg() {
		return actualWeightKg;
	}

	public void setActualWeightKg(BigDecimal actualWeightKg) {
		this.actualWeightKg = actualWeightKg;
	}

	public BigDecimal getActualRpe() {
		return actualRpe;
	}

	public void setActualRpe(BigDecimal actualRpe) {
		this.actualRpe = actualRpe;
	}

	public Instant getCompletedAt() {
		return completedAt;
	}

	public void setCompletedAt(Instant completedAt) {
		this.completedAt = completedAt;
	}

	public boolean isDone() {
		return completedAt != null;
	}

}
