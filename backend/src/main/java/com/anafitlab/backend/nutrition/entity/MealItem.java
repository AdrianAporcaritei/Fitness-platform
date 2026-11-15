package com.anafitlab.backend.nutrition.entity;

import java.math.BigDecimal;
import java.time.Instant;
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
@Table(name = "meal_item")
public class MealItem {

	@Id
	@GeneratedValue(strategy = GenerationType.UUID)
	private UUID id;

	@ManyToOne(fetch = FetchType.LAZY, optional = false)
	@JoinColumn(name = "meal_id", nullable = false)
	private Meal meal;

	@Enumerated(EnumType.STRING)
	@Column(name = "kind", nullable = false)
	private MealItemKind kind;

	@Column(name = "position", nullable = false)
	private int position;

	@Column(name = "food_id")
	private UUID foodId;

	@Column(name = "quantity_g")
	private BigDecimal quantityG;

	@Column(name = "portion_count")
	private BigDecimal portionCount;

	@Column(name = "recipe_id")
	private UUID recipeId;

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

	@Column(name = "original_quantity_g")
	private BigDecimal originalQuantityG;

	@Column(name = "original_portion_count")
	private BigDecimal originalPortionCount;

	@Column(name = "original_servings")
	private BigDecimal originalServings;

	@Column(name = "added_by_client", nullable = false)
	private boolean addedByClient;

	@Column(name = "is_removed", nullable = false)
	private boolean removed;

	@Column(name = "modified_by")
	private UUID modifiedBy;

	@Column(name = "modified_at")
	private Instant modifiedAt;

	@OneToMany(mappedBy = "mealItem", cascade = CascadeType.ALL, orphanRemoval = true)
	@OrderBy("position")
	@BatchSize(size = 100)
	private List<MealItemIngredient> ingredients = new ArrayList<>();

	public UUID getId() {
		return id;
	}

	public Meal getMeal() {
		return meal;
	}

	public void setMeal(Meal meal) {
		this.meal = meal;
	}

	public MealItemKind getKind() {
		return kind;
	}

	public void setKind(MealItemKind kind) {
		this.kind = kind;
	}

	public int getPosition() {
		return position;
	}

	public void setPosition(int position) {
		this.position = position;
	}

	public UUID getFoodId() {
		return foodId;
	}

	public void setFoodId(UUID foodId) {
		this.foodId = foodId;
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

	public UUID getRecipeId() {
		return recipeId;
	}

	public void setRecipeId(UUID recipeId) {
		this.recipeId = recipeId;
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

	public BigDecimal getOriginalQuantityG() {
		return originalQuantityG;
	}

	public void setOriginalQuantityG(BigDecimal originalQuantityG) {
		this.originalQuantityG = originalQuantityG;
	}

	public BigDecimal getOriginalPortionCount() {
		return originalPortionCount;
	}

	public void setOriginalPortionCount(BigDecimal originalPortionCount) {
		this.originalPortionCount = originalPortionCount;
	}

	public BigDecimal getOriginalServings() {
		return originalServings;
	}

	public void setOriginalServings(BigDecimal originalServings) {
		this.originalServings = originalServings;
	}

	public boolean getAddedByClient() {
		return addedByClient;
	}

	public void setAddedByClient(boolean addedByClient) {
		this.addedByClient = addedByClient;
	}

	public boolean getRemoved() {
		return removed;
	}

	public void setRemoved(boolean removed) {
		this.removed = removed;
	}

	public UUID getModifiedBy() {
		return modifiedBy;
	}

	public void setModifiedBy(UUID modifiedBy) {
		this.modifiedBy = modifiedBy;
	}

	public Instant getModifiedAt() {
		return modifiedAt;
	}

	public void setModifiedAt(Instant modifiedAt) {
		this.modifiedAt = modifiedAt;
	}

	public List<MealItemIngredient> getIngredients() {
		return ingredients;
	}

}
