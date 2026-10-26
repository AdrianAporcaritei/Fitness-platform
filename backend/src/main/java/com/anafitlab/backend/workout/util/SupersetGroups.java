package com.anafitlab.backend.workout.util;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Objects;

public final class SupersetGroups {

	private SupersetGroups() {
	}

	/** Same length; labels renumbered 1, 2, 3... in order of first appearance; nulls stay null. */
	public static List<Integer> normalize(List<Integer> groups) {
		Map<Integer, Integer> labels = new HashMap<>();
		List<Integer> result = new ArrayList<>(groups.size());
		for (Integer group : groups) {
			if (group == null) {
				result.add(null);
			}
			else {
				result.add(labels.computeIfAbsent(group, g -> labels.size() + 1));
			}
		}
		return result;
	}

	/** Indexes whose group is not one consecutive run of at least 2 members; every member of a bad group is reported. */
	public static List<Integer> invalidIndexes(List<Integer> groups) {
		List<Integer> invalid = new ArrayList<>();
		for (int i = 0; i < groups.size(); i++) {
			Integer group = groups.get(i);
			if (group != null && !inValidGroup(groups, group)) {
				invalid.add(i);
			}
		}
		return invalid;
	}

	private static boolean inValidGroup(List<Integer> groups, Integer group) {
		int first = groups.indexOf(group);
		int last = groups.lastIndexOf(group);
		if (last - first < 1) {
			return false;
		}
		for (int i = first; i <= last; i++) {
			if (!Objects.equals(groups.get(i), group)) {
				return false;
			}
		}
		return true;
	}

}
