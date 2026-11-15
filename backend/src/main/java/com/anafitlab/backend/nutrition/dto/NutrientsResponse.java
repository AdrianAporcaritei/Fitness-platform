package com.anafitlab.backend.nutrition.dto;

import java.math.BigDecimal;

/** The five tracked values of an item, meal or day. */
public record NutrientsResponse(BigDecimal kcal, BigDecimal proteinG, BigDecimal carbsG, BigDecimal fatG,
		BigDecimal fibreG) {
}
