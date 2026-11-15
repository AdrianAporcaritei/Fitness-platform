package com.anafitlab.backend.nutrition.entity;

import java.math.BigDecimal;
import java.util.UUID;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;

@Entity
@Table(name = "recipe_ingredient")
public class RecipeIngredient {

	@Id
	@GeneratedValue(strategy = GenerationType.UUID)
	private UUID id;

	@ManyToOne(fetch = FetchType.LAZY, optional = false)
	@JoinColumn(name = "recipe_id", nullable = false)
	private Recipe recipe;

	@Column(name = "food_id", nullable = false)
	private UUID foodId;

	@Column(name = "quantity_g", nullable = false)
	private BigDecimal quantityG;

	@Column(name = "portion_count")
	private BigDecimal portionCount;

	@Column(name = "position", nullable = false)
	private int position;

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

	public UUID getId() {
		return id;
	}

	public Recipe getRecipe() {
		return recipe;
	}

	public void setRecipe(Recipe recipe) {
		this.recipe = recipe;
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

	public int getPosition() {
		return position;
	}

	public void setPosition(int position) {
		this.position = position;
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

}
