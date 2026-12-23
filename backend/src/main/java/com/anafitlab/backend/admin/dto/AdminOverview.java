package com.anafitlab.backend.admin.dto;

/** Counts of coach and client accounts, and the coach signup switch. */
public record AdminOverview(long coaches, long clients, long signupsLast7Days, long signupsLast30Days, long pending,
		long suspended, boolean coachSignupEnabled) {
}
