package com.anafitlab.backend.nutrition.dto;

import java.util.UUID;

/** Whose food this is, relative to the caller. */
public enum FoodOwner {
	OWN, COACH, CLIENT, LIBRARY;

	/** A food used in a coach's recipe or meal plan: the library, the caller's own, otherwise the coach's. */
	public static FoodOwner relativeTo(boolean library, UUID ownerId, UUID callerId) {
		return relativeTo(library, ownerId, callerId, null);
	}

	/** In a client's plan: the library, the caller's own, the client's (CLIENT), otherwise the coach's. */
	public static FoodOwner relativeTo(boolean library, UUID ownerId, UUID callerId, UUID clientId) {
		if (library) {
			return LIBRARY;
		}
		if (callerId.equals(ownerId)) {
			return OWN;
		}
		return clientId != null && clientId.equals(ownerId) ? CLIENT : COACH;
	}

}
