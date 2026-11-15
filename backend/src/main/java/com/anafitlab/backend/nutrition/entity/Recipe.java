package com.anafitlab.backend.nutrition.entity;

import java.math.BigDecimal;
import java.time.Instant;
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
@Table(name = "recipe")
public class Recipe {

	@Id
	@GeneratedValue(strategy = GenerationType.UUID)
	private UUID id;

	@Column(name = "owner_id", nullable = false)
	private UUID ownerId;

	@Column(name = "title", nullable = false)
	private String title;

	@Column(name = "language", nullable = false)
	private String language;

	@Column(name = "description")
	private String description;

	@Column(name = "instructions")
	private String instructions;

	@Column(name = "servings", nullable = false)
	private int servings;

	@Column(name = "prep_minutes")
	private Integer prepMinutes;

	@Column(name = "cook_minutes")
	private Integer cookMinutes;

	@Enumerated(EnumType.STRING)
	@Column(name = "visibility", nullable = false)
	private RecipeVisibility visibility;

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

	@Column(name = "deleted_at")
	private Instant deletedAt;

	@CreationTimestamp
	@Column(name = "created_at", nullable = false, updatable = false)
	private Instant createdAt;

	@UpdateTimestamp
	@Column(name = "updated_at", nullable = false)
	private Instant updatedAt;

	@OneToMany(mappedBy = "recipe", cascade = CascadeType.ALL, orphanRemoval = true)
	@OrderBy("position")
	private List<RecipeIngredient> ingredients = new ArrayList<>();

	public UUID getId() {
		return id;
	}

	public UUID getOwnerId() {
		return ownerId;
	}

	public void setOwnerId(UUID ownerId) {
		this.ownerId = ownerId;
	}

	public String getTitle() {
		return title;
	}

	public void setTitle(String title) {
		this.title = title;
	}

	public String getLanguage() {
		return language;
	}

	public void setLanguage(String language) {
		this.language = language;
	}

	public String getDescription() {
		return description;
	}

	public void setDescription(String description) {
		this.description = description;
	}

	public String getInstructions() {
		return instructions;
	}

	public void setInstructions(String instructions) {
		this.instructions = instructions;
	}

	public int getServings() {
		return servings;
	}

	public void setServings(int servings) {
		this.servings = servings;
	}

	public Integer getPrepMinutes() {
		return prepMinutes;
	}

	public void setPrepMinutes(Integer prepMinutes) {
		this.prepMinutes = prepMinutes;
	}

	public Integer getCookMinutes() {
		return cookMinutes;
	}

	public void setCookMinutes(Integer cookMinutes) {
		this.cookMinutes = cookMinutes;
	}

	public RecipeVisibility getVisibility() {
		return visibility;
	}

	public void setVisibility(RecipeVisibility visibility) {
		this.visibility = visibility;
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

	public Instant getDeletedAt() {
		return deletedAt;
	}

	public void setDeletedAt(Instant deletedAt) {
		this.deletedAt = deletedAt;
	}

	public Instant getCreatedAt() {
		return createdAt;
	}

	/**
	 * Marks the recipe as changed so the update timestamp moves even when only its ingredients changed.
	 * The value is replaced by Hibernate's {@code @UpdateTimestamp} at flush.
	 */
	public void touch(Instant now) {
		this.updatedAt = now;
	}

	public Instant getUpdatedAt() {
		return updatedAt;
	}

	public List<RecipeIngredient> getIngredients() {
		return ingredients;
	}

}
