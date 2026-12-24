package com.anafitlab.backend.auth.service;

import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.ratelimit.RateLimitProperties;
import com.anafitlab.backend.common.ratelimit.RateLimiter;

/** Confirms a sensitive action of a signed-in user with their own password. */
@Component
public class PasswordCheck {

	private final RateLimiter rateLimiter;
	private final RateLimitProperties limits;
	private final PasswordEncoder passwordEncoder;

	PasswordCheck(RateLimiter rateLimiter, RateLimitProperties limits, PasswordEncoder passwordEncoder) {
		this.rateLimiter = rateLimiter;
		this.limits = limits;
		this.passwordEncoder = passwordEncoder;
	}

	/** Wrong passwords count towards the login limit. */
	public void require(AppUser user, String password) {
		rateLimiter.hit(AuthService.LOGIN_EMAIL_BUCKET, user.getEmail(), limits.loginEmail().limit());
		if (!passwordEncoder.matches(password, user.getPasswordHash())) {
			throw new ApiException(HttpStatus.BAD_REQUEST, "INVALID_CURRENT_PASSWORD");
		}
		rateLimiter.refund(AuthService.LOGIN_EMAIL_BUCKET, user.getEmail());
	}

}
