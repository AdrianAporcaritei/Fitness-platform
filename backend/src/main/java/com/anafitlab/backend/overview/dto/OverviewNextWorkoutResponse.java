package com.anafitlab.backend.overview.dto;

import java.time.LocalDate;
import java.util.UUID;

public record OverviewNextWorkoutResponse(UUID id, String name, LocalDate date) {
}
