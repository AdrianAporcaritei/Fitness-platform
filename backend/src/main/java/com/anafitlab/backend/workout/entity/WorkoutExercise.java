package com.anafitlab.backend.workout.entity;

import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

import jakarta.persistence.CascadeType;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.OneToMany;
import jakarta.persistence.OrderBy;
import jakarta.persistence.Table;

@Entity
@Table(name = "workout_exercise")
public class WorkoutExercise {

	@Id
	@GeneratedValue(strategy = GenerationType.UUID)
	private UUID id;

	@ManyToOne(fetch = FetchType.LAZY, optional = false)
	@JoinColumn(name = "workout_id", nullable = false)
	private Workout workout;

	@Column(name = "exercise_id", nullable = false)
	private UUID exerciseId;

	@Column(name = "position", nullable = false)
	private int position;

	@Column(name = "superset_group")
	private Integer supersetGroup;

	@Column(name = "rest_seconds")
	private Integer restSeconds;

	@Column(name = "coach_notes")
	private String coachNotes;

	@OneToMany(mappedBy = "workoutExercise", cascade = CascadeType.ALL, orphanRemoval = true)
	@OrderBy("setNumber")
	private List<WorkoutSet> sets = new ArrayList<>();

	public UUID getId() {
		return id;
	}

	public Workout getWorkout() {
		return workout;
	}

	public void setWorkout(Workout workout) {
		this.workout = workout;
	}

	public UUID getExerciseId() {
		return exerciseId;
	}

	public void setExerciseId(UUID exerciseId) {
		this.exerciseId = exerciseId;
	}

	public int getPosition() {
		return position;
	}

	public void setPosition(int position) {
		this.position = position;
	}

	public Integer getSupersetGroup() {
		return supersetGroup;
	}

	public void setSupersetGroup(Integer supersetGroup) {
		this.supersetGroup = supersetGroup;
	}

	public Integer getRestSeconds() {
		return restSeconds;
	}

	public void setRestSeconds(Integer restSeconds) {
		this.restSeconds = restSeconds;
	}

	public String getCoachNotes() {
		return coachNotes;
	}

	public void setCoachNotes(String coachNotes) {
		this.coachNotes = coachNotes;
	}

	public List<WorkoutSet> getSets() {
		return sets;
	}

}
