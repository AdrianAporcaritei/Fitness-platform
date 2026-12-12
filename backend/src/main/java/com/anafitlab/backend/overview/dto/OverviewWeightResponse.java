package com.anafitlab.backend.overview.dto;

import java.math.BigDecimal;
import java.time.LocalDate;

/** changeKg and comparedOn are null when no weigh-in is at least 30 days earlier. */
public record OverviewWeightResponse(BigDecimal kg, LocalDate measuredOn, BigDecimal changeKg, LocalDate comparedOn) {
}
