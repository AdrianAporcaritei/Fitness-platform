package com.anafitlab.backend.common.security;

import java.nio.charset.StandardCharsets;
import java.time.Clock;
import java.time.Duration;
import java.util.UUID;

import javax.crypto.SecretKey;
import javax.crypto.spec.SecretKeySpec;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.oauth2.core.DelegatingOAuth2TokenValidator;
import org.springframework.security.oauth2.core.OAuth2Error;
import org.springframework.security.oauth2.core.OAuth2TokenValidator;
import org.springframework.security.oauth2.core.OAuth2TokenValidatorResult;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtTimestampValidator;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;
import org.springframework.security.oauth2.jwt.NimbusJwtEncoder;

import com.nimbusds.jose.jwk.source.ImmutableSecret;

/** HS256 access-token encoder and decoder; the secret must be at least 256 bits (32 UTF-8 bytes). */
@Configuration(proxyBeanMethods = false)
public class JwtConfig {

	static final int MIN_SECRET_BYTES = 32;

	@Bean
	JwtEncoder jwtEncoder(JwtProperties properties) {
		return new NimbusJwtEncoder(new ImmutableSecret<>(secretKey(properties)));
	}

	@Bean
	JwtDecoder jwtDecoder(JwtProperties properties, Clock clock, DeletedUsers deletedUsers) {
		NimbusJwtDecoder decoder = NimbusJwtDecoder.withSecretKey(secretKey(properties))
				.macAlgorithm(MacAlgorithm.HS256).build();
		JwtTimestampValidator timestamps = new JwtTimestampValidator(Duration.ZERO);
		timestamps.setClock(clock);
		timestamps.setAllowEmptyExpiryClaim(false);
		decoder.setJwtValidator(new DelegatingOAuth2TokenValidator<>(timestamps, notDeleted(deletedUsers)));
		return decoder;
	}

	private static OAuth2TokenValidator<Jwt> notDeleted(DeletedUsers deletedUsers) {
		return jwt -> isDeletedSubject(jwt.getSubject(), deletedUsers)
				? OAuth2TokenValidatorResult.failure(new OAuth2Error("invalid_token", "Account deleted", null))
				: OAuth2TokenValidatorResult.success();
	}

	/** A missing or non-UUID subject names no deleted account; the consumers of the token reject it themselves. */
	private static boolean isDeletedSubject(String subject, DeletedUsers deletedUsers) {
		if (subject == null) {
			return false;
		}
		try {
			return deletedUsers.isDeleted(UUID.fromString(subject));
		}
		catch (IllegalArgumentException ex) {
			return false;
		}
	}

	private static SecretKey secretKey(JwtProperties properties) {
		String secret = properties.secret();
		if (secret == null) {
			throw new IllegalStateException("app.jwt.secret is required");
		}
		byte[] bytes = secret.getBytes(StandardCharsets.UTF_8);
		if (bytes.length < MIN_SECRET_BYTES) {
			throw new IllegalStateException(
					"app.jwt.secret must be at least " + MIN_SECRET_BYTES + " bytes (256 bits), got " + bytes.length);
		}
		return new SecretKeySpec(bytes, "HmacSHA256");
	}

}
