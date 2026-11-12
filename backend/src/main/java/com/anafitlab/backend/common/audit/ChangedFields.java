package com.anafitlab.backend.common.audit;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import java.util.Objects;

/** Collects the names of fields whose value changed, in call order. */
public final class ChangedFields {

	private final List<String> names = new ArrayList<>();

	private ChangedFields() {
	}

	public static ChangedFields start() {
		return new ChangedFields();
	}

	public ChangedFields compare(String name, Object before, Object after) {
		if (!same(before, after)) {
			names.add(name);
		}
		return this;
	}

	public List<String> names() {
		return List.copyOf(names);
	}

	private static boolean same(Object a, Object b) {
		if (a instanceof BigDecimal x && b instanceof BigDecimal y) {
			return x.compareTo(y) == 0;
		}
		return Objects.equals(a, b);
	}

}
