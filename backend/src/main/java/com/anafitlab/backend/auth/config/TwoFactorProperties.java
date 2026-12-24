package com.anafitlab.backend.auth.config;

import org.springframework.boot.context.properties.ConfigurationProperties;

/** {@code app.two-factor.*}: the server secret that protects authenticator keys and backup codes in the database. */
@ConfigurationProperties("app.two-factor")
public record TwoFactorProperties(String key) {

	/** Leaves the key out. */
	@Override
	public String toString() {
		return "TwoFactorProperties[]";
	}

}
