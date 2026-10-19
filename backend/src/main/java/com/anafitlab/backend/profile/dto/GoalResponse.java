package com.anafitlab.backend.profile.dto;

import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;

import com.anafitlab.backend.profile.entity.Goal;
import com.anafitlab.backend.profile.entity.GoalStatus;
import com.anafitlab.backend.profile.entity.GoalType;
import com.anafitlab.backend.profile.entity.GoalUnit;

public record GoalResponse(UUID id, GoalType type, String description, BigDecimal startValue,
		BigDecimal targetValue, GoalUnit unit, LocalDate targetDate, GoalStatus status, AuthorResponse setBy,
		Instant createdAt, Instant updatedAt, Instant closedAt, boolean canEdit, boolean canChangeStatus) {

	/**
	 * @param author the goal's author, or null when unknown (deleted account)
	 * @param callerId the caller's user id
	 * @param canWrite whether the caller has write access to the client's data
	 */
	public static GoalResponse from(Goal goal, AuthorResponse author, UUID callerId, boolean canWrite) {
		boolean active = goal.getStatus() == GoalStatus.ACTIVE;
		return new GoalResponse(goal.getId(), goal.getType(), goal.getDescription(), goal.getStartValue(),
				goal.getTargetValue(), goal.getUnit(), goal.getTargetDate(), goal.getStatus(), author,
				goal.getCreatedAt(), goal.getUpdatedAt(), goal.getClosedAt(),
				canWrite && active && callerId.equals(goal.getSetBy()), canWrite && active);
	}

}
