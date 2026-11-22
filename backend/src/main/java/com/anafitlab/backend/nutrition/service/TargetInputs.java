package com.anafitlab.backend.nutrition.service;

import java.time.LocalDate;

/** The calculation input with the dates of the measurements it used; {@code bodyFatMeasuredOn} is null when unused. */
public record TargetInputs(CalculationInput input, LocalDate weightMeasuredOn, LocalDate bodyFatMeasuredOn) {
}
