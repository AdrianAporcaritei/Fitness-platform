package com.anafitlab.backend.common.error;

import java.util.List;

/** Cross-field validation failure raised from services; mapped to 400 VALIDATION_FAILED with per-field codes. */
public class FieldValidationException extends RuntimeException {

	private final List<FieldViolation> errors;

	public FieldValidationException(List<FieldViolation> errors) {
		super("Validation failed: " + errors);
		this.errors = List.copyOf(errors);
	}

	public static FieldValidationException of(String field, String code) {
		return new FieldValidationException(List.of(new FieldViolation(field, code)));
	}

	public List<FieldViolation> errors() {
		return errors;
	}

	public record FieldViolation(String field, String code) {
	}

}
