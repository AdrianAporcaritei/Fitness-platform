package com.anafitlab.backend.nutrition.dto;

/** Eaten: ticked meals plus extras. Planned: the plan day totals, null without a plan day. */
public record DiaryTotalsResponse(NutrientsResponse eaten, NutrientsResponse planned) {
}
