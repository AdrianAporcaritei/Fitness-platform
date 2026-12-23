package com.anafitlab.backend.auth.entity;

/** What a user agreed to; stored in {@code user_consent.type}. */
public enum ConsentType {

	/** Terms accepted, privacy policy read, at least 18 years old. */
	TERMS,

	/** Explicit consent to the processing of health data (clients). */
	HEALTH_DATA

}
