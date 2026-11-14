package com.anafitlab.backend.nutrition.repository;

import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;

import com.anafitlab.backend.nutrition.entity.Food;

public interface FoodRepository extends JpaRepository<Food, UUID> {

}
