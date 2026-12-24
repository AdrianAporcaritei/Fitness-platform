package com.anafitlab.backend.auth.service;

/** A new authenticator key, as Base32 text and as the content of the QR code. */
public record NewTwoFactorKey(String secret, String otpauthUri) {

	/** Leaves the key out, so it cannot reach a log. */
	@Override
	public String toString() {
		return "NewTwoFactorKey[]";
	}

}
