package com.anafitlab.backend.admin.dto;

public record TwoFactorSetup(String secret, String otpauthUri) {

	/** Leaves the secrets out, so they cannot reach a log. */
	@Override
	public String toString() {
		return "TwoFactorSetup[]";
	}

}
