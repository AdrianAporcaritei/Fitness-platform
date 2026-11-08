package com.anafitlab.backend.workout.dto;

import java.time.LocalDate;
import java.util.List;

/** The ticked sets of the client's previous completed workout with an exercise. */
public record LastTime(LocalDate date, List<LastTimeSet> sets) {

}
