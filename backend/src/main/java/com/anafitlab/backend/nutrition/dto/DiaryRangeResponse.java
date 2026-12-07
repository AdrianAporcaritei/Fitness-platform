package com.anafitlab.backend.nutrition.dto;

import java.time.LocalDate;
import java.util.List;

public record DiaryRangeResponse(LocalDate from, LocalDate to, List<DiaryDaySummaryResponse> days) {
}
