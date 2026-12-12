package com.anafitlab.backend.dashboard.dto;

import java.time.LocalDate;

/** count, ofDays and since are null where the reason type does not use them. */
public record AttentionReasonResponse(AttentionReasonType type, Integer count, Integer ofDays, LocalDate since) {
}
