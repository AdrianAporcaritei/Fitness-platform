package com.anafitlab.backend.workout.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
import org.hibernate.annotations.CreationTimestamp;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.annotations.UpdateTimestamp;
import org.hibernate.type.SqlTypes;

@Entity
@Table(name = "exercise")
public class Exercise {

	@Id
	@GeneratedValue(strategy = GenerationType.UUID)
	private UUID id;

	@Column(name = "name", nullable = false)
	private String name;

	@Enumerated(EnumType.STRING)
	@Column(name = "primary_muscle_group", nullable = false)
	private MuscleGroup primaryMuscleGroup;

	@JdbcTypeCode(SqlTypes.ARRAY)
	@Column(name = "secondary_muscle_groups", nullable = false)
	private List<String> secondaryMuscleGroups = List.of();

	@Enumerated(EnumType.STRING)
	@Column(name = "equipment")
	private Equipment equipment;

	@Column(name = "instructions", nullable = false)
	private String instructions = "";

	@Column(name = "video_url")
	private String videoUrl;

	@Column(name = "owner_id")
	private UUID ownerId;

	@CreationTimestamp
	@Column(name = "created_at", nullable = false, updatable = false)
	private Instant createdAt;

	@UpdateTimestamp
	@Column(name = "updated_at", nullable = false)
	private Instant updatedAt;

	@Column(name = "deleted_at")
	private Instant deletedAt;

	public UUID getId() {
		return id;
	}

	public String getName() {
		return name;
	}

	public void setName(String name) {
		this.name = name;
	}

	public MuscleGroup getPrimaryMuscleGroup() {
		return primaryMuscleGroup;
	}

	public void setPrimaryMuscleGroup(MuscleGroup primaryMuscleGroup) {
		this.primaryMuscleGroup = primaryMuscleGroup;
	}

	public List<String> getSecondaryMuscleGroups() {
		return secondaryMuscleGroups;
	}

	public void setSecondaryMuscleGroups(List<String> secondaryMuscleGroups) {
		this.secondaryMuscleGroups = secondaryMuscleGroups;
	}

	public Equipment getEquipment() {
		return equipment;
	}

	public void setEquipment(Equipment equipment) {
		this.equipment = equipment;
	}

	public String getInstructions() {
		return instructions;
	}

	public void setInstructions(String instructions) {
		this.instructions = instructions;
	}

	public String getVideoUrl() {
		return videoUrl;
	}

	public void setVideoUrl(String videoUrl) {
		this.videoUrl = videoUrl;
	}

	public UUID getOwnerId() {
		return ownerId;
	}

	public void setOwnerId(UUID ownerId) {
		this.ownerId = ownerId;
	}

	public Instant getCreatedAt() {
		return createdAt;
	}

	public Instant getUpdatedAt() {
		return updatedAt;
	}

	public Instant getDeletedAt() {
		return deletedAt;
	}

	public void setDeletedAt(Instant deletedAt) {
		this.deletedAt = deletedAt;
	}

	public boolean isGlobal() {
		return ownerId == null;
	}

}
