package com.anafitlab.backend.notification.dto;

import java.time.LocalDate;
import java.util.UUID;

import com.fasterxml.jackson.annotation.JsonInclude;

/**
 * What a notification points to, as one flat object: each type fills only its own fields, and the factories are the
 * only shapes written. Text is not stored; the app builds it from the type and these values.
 */
@JsonInclude(JsonInclude.Include.NON_NULL)
public record NotificationPayload(String kind, UUID workoutId, String workoutName, Integer stars, UUID planId,
		String planName, LocalDate startDate, LocalDate date, LocalDate weekStart, UUID reviewId, UUID taskId,
		String title, LocalDate dueDate) {

	public static NotificationPayload workoutCompleted(UUID workoutId, String workoutName, Integer stars) {
		return new NotificationPayload(null, workoutId, workoutName, stars, null, null, null, null, null, null,
				null, null, null);
	}

	public static NotificationPayload workoutSkipped(UUID workoutId, String workoutName) {
		return new NotificationPayload(null, workoutId, workoutName, null, null, null, null, null, null, null,
				null, null, null);
	}

	public static NotificationPayload recipeCustomized(LocalDate date) {
		return new NotificationPayload(null, null, null, null, null, null, null, date, null, null, null, null, null);
	}

	public static NotificationPayload workoutPlanAssigned(UUID planId, String planName, LocalDate startDate) {
		return new NotificationPayload("PLAN", null, null, null, planId, planName, startDate, null, null, null,
				null, null, null);
	}

	public static NotificationPayload workoutBooked(UUID workoutId, String workoutName, LocalDate date) {
		return new NotificationPayload("BOOKING", workoutId, workoutName, null, null, null, null, date, null,
				null, null, null, null);
	}

	public static NotificationPayload mealPlanAssigned(UUID planId, String planName, LocalDate startDate) {
		return new NotificationPayload(null, null, null, null, planId, planName, startDate, null, null, null,
				null, null, null);
	}

	public static NotificationPayload weeklyReviewPosted(UUID reviewId, LocalDate weekStart) {
		return new NotificationPayload(null, null, null, null, null, null, null, null, weekStart, reviewId, null,
				null, null);
	}

	public static NotificationPayload nutritionDayReviewed(LocalDate date) {
		return new NotificationPayload(null, null, null, null, null, null, null, date, null, null, null, null, null);
	}

	public static NotificationPayload taskAssigned(UUID taskId, String title, LocalDate dueDate) {
		return new NotificationPayload(null, null, null, null, null, null, null, null, null, null, taskId, title,
				dueDate);
	}

	public static NotificationPayload taskCompleted(UUID taskId, String title) {
		return new NotificationPayload(null, null, null, null, null, null, null, null, null, null, taskId, title, null);
	}

}
