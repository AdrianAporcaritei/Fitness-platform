package com.anafitlab.backend.nutrition.dto;

import java.util.UUID;

/** Whose food this is, relative to the caller. */
public enum FoodOwner {
	OWN, COACH, CLIENT, LIBRARY;

	/** A food used in a coach's recipe or meal plan: the library, the caller's own, otherwise the coach's. */
	public static FoodOwner relativeTo(boolean library, UUID ownerId, UUID callerId) {
		return library ? LIBRARY : callerId.equals(ownerId) ? OWN : COACH;
	}

}
