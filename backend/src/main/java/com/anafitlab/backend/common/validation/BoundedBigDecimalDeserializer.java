package com.anafitlab.backend.common.validation;

import java.math.BigDecimal;

import tools.jackson.core.JacksonException;
import tools.jackson.core.JsonParser;
import tools.jackson.databind.DeserializationContext;
import tools.jackson.databind.deser.jdk.NumberDeserializers.BigDecimalDeserializer;

/**
 * Rejects JSON numbers with absurd magnitude or precision while parsing. A value like {@code 1e99999999} is a few
 * bytes on the wire and cheap to parse, but rounding it ({@code setScale}, as our request records do before
 * validation) builds a number with millions of digits and ties up a CPU for minutes. No value in this API needs more
 * than {@value #MAX_INTEGER_DIGITS} digits before or {@value #MAX_FRACTION_DIGITS} after the decimal point; anything
 * larger fails here as a malformed request, and in-range checks stay with bean validation.
 */
class BoundedBigDecimalDeserializer extends BigDecimalDeserializer {

	static final int MAX_INTEGER_DIGITS = 15;

	static final int MAX_FRACTION_DIGITS = 15;

	@Override
	public BigDecimal deserialize(JsonParser p, DeserializationContext ctxt) throws JacksonException {
		BigDecimal value = super.deserialize(p, ctxt);
		if (value == null) {
			return null;
		}
		// precision - scale is the number of digits before the decimal point; both are cheap to read.
		if (value.precision() - value.scale() > MAX_INTEGER_DIGITS || value.scale() > MAX_FRACTION_DIGITS) {
			return ctxt.reportInputMismatch(this, "Number out of the supported range");
		}
		return value;
	}

}
