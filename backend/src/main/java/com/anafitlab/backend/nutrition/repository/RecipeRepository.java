package com.anafitlab.backend.nutrition.repository;

import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;

import com.anafitlab.backend.nutrition.entity.Recipe;

public interface RecipeRepository extends JpaRepository<Recipe, UUID> {

}
