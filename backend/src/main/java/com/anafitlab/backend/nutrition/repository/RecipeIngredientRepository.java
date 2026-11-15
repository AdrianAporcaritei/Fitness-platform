package com.anafitlab.backend.nutrition.repository;

import java.util.List;
import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;

import com.anafitlab.backend.nutrition.entity.RecipeIngredient;

public interface RecipeIngredientRepository extends JpaRepository<RecipeIngredient, UUID> {

	List<RecipeIngredient> findByFoodId(UUID foodId);

}
