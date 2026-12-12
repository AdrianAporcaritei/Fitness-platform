package com.anafitlab.backend.profile.service;

import java.math.BigDecimal;
import java.time.LocalDate;

/** A weigh-in and its change since the one at least 30 days before it; the change fields are null without one. */
public record WeightOn(BigDecimal kg, LocalDate measuredOn, BigDecimal changeKg, LocalDate comparedOn) {
}
