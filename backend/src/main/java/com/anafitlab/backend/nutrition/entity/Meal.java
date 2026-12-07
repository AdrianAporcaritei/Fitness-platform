package com.anafitlab.backend.nutrition.entity;

import java.time.Instant;
import java.time.LocalTime;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

import org.hibernate.annotations.BatchSize;

import jakarta.persistence.CascadeType;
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
import jakarta.persistence.OneToMany;
import jakarta.persistence.OrderBy;
import jakarta.persistence.Table;

@Entity
@Table(name = "meal")
public class Meal {

	@Id
	@GeneratedValue(strategy = GenerationType.UUID)
	private UUID id;

	@ManyToOne(fetch = FetchType.LAZY, optional = false)
	@JoinColumn(name = "meal_plan_day_id", nullable = false)
	private MealPlanDay day;

	@Enumerated(EnumType.STRING)
	@Column(name = "meal_type", nullable = false)
	private MealType mealType;

	@Column(name = "name")
	private String name;

	@Column(name = "time_of_day")
	private LocalTime timeOfDay;

	@Column(name = "position", nullable = false)
	private int position;

	/** Set only on meals of client plan copies; null when not ticked. */
	@Column(name = "eaten_at")
	private Instant eatenAt;

	@OneToMany(mappedBy = "meal", cascade = CascadeType.ALL, orphanRemoval = true)
	@OrderBy("position")
	@BatchSize(size = 100)
	private List<MealItem> items = new ArrayList<>();

	public UUID getId() {
		return id;
	}

	public MealPlanDay getDay() {
		return day;
	}

	public void setDay(MealPlanDay day) {
		this.day = day;
	}

	public MealType getMealType() {
		return mealType;
	}

	public void setMealType(MealType mealType) {
		this.mealType = mealType;
	}

	public String getName() {
		return name;
	}

	public void setName(String name) {
		this.name = name;
	}

	public LocalTime getTimeOfDay() {
		return timeOfDay;
	}

	public void setTimeOfDay(LocalTime timeOfDay) {
		this.timeOfDay = timeOfDay;
	}

	public int getPosition() {
		return position;
	}

	public void setPosition(int position) {
		this.position = position;
	}

	public Instant getEatenAt() {
		return eatenAt;
	}

	public void setEatenAt(Instant eatenAt) {
		this.eatenAt = eatenAt;
	}

	public List<MealItem> getItems() {
		return items;
	}

}
