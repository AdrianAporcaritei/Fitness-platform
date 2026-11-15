package com.anafitlab.backend.nutrition.repository;

import java.util.Collection;
import java.util.List;
import java.util.UUID;

import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;

import com.anafitlab.backend.nutrition.entity.Recipe;

public interface RecipeRepository extends JpaRepository<Recipe, UUID> {

	/** Recipes with their ingredients in one query (deleted ones included). */
	@EntityGraph(attributePaths = "ingredients")
	List<Recipe> findWithIngredientsByIdIn(Collection<UUID> ids);

}
