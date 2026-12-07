package com.anafitlab.backend.nutrition.dto;

import java.time.LocalDate;

public record DiaryDaySummaryResponse(LocalDate date, NutrientsResponse eaten, DayTargetResponse target) {
}
