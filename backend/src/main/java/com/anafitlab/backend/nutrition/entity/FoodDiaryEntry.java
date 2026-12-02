package com.anafitlab.backend.nutrition.entity;

import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;

/** One extra a client logged on a diary day; the name and nutrients are a snapshot taken at logging. */
@Entity
@Table(name = "food_diary_entry")
public class FoodDiaryEntry {

	@Id
	@GeneratedValue(strategy = GenerationType.UUID)
	private UUID id;

	@Column(name = "diary_id", nullable = false)
	private UUID diaryId;

	@Enumerated(EnumType.STRING)
	@Column(name = "meal_type", nullable = false)
	private MealType mealType;

	@JdbcTypeCode(SqlTypes.SMALLINT)
	@Column(name = "position", nullable = false)
	private int position;

	@Enumerated(EnumType.STRING)
	@Column(name = "kind", nullable = false)
	private DiaryEntryKind kind;

	@Column(name = "food_id")
	private UUID foodId;

	@Column(name = "recipe_id")
	private UUID recipeId;

	@Column(name = "name", nullable = false)
	private String name;

	@Column(name = "quantity_g")
	private BigDecimal quantityG;

	@Column(name = "portion_count")
	private BigDecimal portionCount;

	@Column(name = "servings")
	private BigDecimal servings;

	@Column(name = "kcal", nullable = false)
	private BigDecimal kcal;

	@Column(name = "protein_g", nullable = false)
	private BigDecimal proteinG;

	@Column(name = "carbs_g", nullable = false)
	private BigDecimal carbsG;

	@Column(name = "fat_g", nullable = false)
	private BigDecimal fatG;

	@Column(name = "fibre_g", nullable = false)
	private BigDecimal fibreG;

	@Column(name = "logged_at", nullable = false)
	private Instant loggedAt;

	public UUID getId() {
		return id;
	}

	public UUID getDiaryId() {
		return diaryId;
	}

	public void setDiaryId(UUID diaryId) {
		this.diaryId = diaryId;
	}

	public MealType getMealType() {
		return mealType;
	}

	public void setMealType(MealType mealType) {
		this.mealType = mealType;
	}

	public int getPosition() {
		return position;
	}

	public void setPosition(int position) {
		this.position = position;
	}

	public DiaryEntryKind getKind() {
		return kind;
	}

	public void setKind(DiaryEntryKind kind) {
		this.kind = kind;
	}

	public UUID getFoodId() {
		return foodId;
	}

	public void setFoodId(UUID foodId) {
		this.foodId = foodId;
	}

	public UUID getRecipeId() {
		return recipeId;
	}

	public void setRecipeId(UUID recipeId) {
		this.recipeId = recipeId;
	}

	public String getName() {
		return name;
	}

	public void setName(String name) {
		this.name = name;
	}

	public BigDecimal getQuantityG() {
		return quantityG;
	}

	public void setQuantityG(BigDecimal quantityG) {
		this.quantityG = quantityG;
	}

	public BigDecimal getPortionCount() {
		return portionCount;
	}

	public void setPortionCount(BigDecimal portionCount) {
		this.portionCount = portionCount;
	}

	public BigDecimal getServings() {
		return servings;
	}

	public void setServings(BigDecimal servings) {
		this.servings = servings;
	}

	public BigDecimal getKcal() {
		return kcal;
	}

	public void setKcal(BigDecimal kcal) {
		this.kcal = kcal;
	}

	public BigDecimal getProteinG() {
		return proteinG;
	}

	public void setProteinG(BigDecimal proteinG) {
		this.proteinG = proteinG;
	}

	public BigDecimal getCarbsG() {
		return carbsG;
	}

	public void setCarbsG(BigDecimal carbsG) {
		this.carbsG = carbsG;
	}

	public BigDecimal getFatG() {
		return fatG;
	}

	public void setFatG(BigDecimal fatG) {
		this.fatG = fatG;
	}

	public BigDecimal getFibreG() {
		return fibreG;
	}

	public void setFibreG(BigDecimal fibreG) {
		this.fibreG = fibreG;
	}

	public Instant getLoggedAt() {
		return loggedAt;
	}

	public void setLoggedAt(Instant loggedAt) {
		this.loggedAt = loggedAt;
	}

}
