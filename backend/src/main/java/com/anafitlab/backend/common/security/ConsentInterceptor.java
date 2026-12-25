package com.anafitlab.backend.common.security;

import java.util.UUID;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import org.springframework.http.HttpStatus;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationToken;
import org.springframework.stereotype.Component;
import org.springframework.web.servlet.HandlerInterceptor;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.service.ConsentService;
import com.anafitlab.backend.common.error.ApiException;

/** 403 CONSENT_REQUIRED until the user has accepted the current legal texts, except where they manage the account. */
@Component
class ConsentInterceptor implements HandlerInterceptor, WebMvcConfigurer {

	private static final String API = "/api/v1";

	private final ConsentService consents;

	ConsentInterceptor(ConsentService consents) {
		this.consents = consents;
	}

	@Override
	public void addInterceptors(InterceptorRegistry registry) {
		registry.addInterceptor(this)
				.addPathPatterns(API + "/**")
				.excludePathPatterns(API + "/me", API + "/me/password", API + "/me/consents",
						API + "/me/email-change/**", API + "/auth/**", API + "/invites/**");
	}

	@Override
	public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler) {
		if (SecurityContextHolder.getContext().getAuthentication() instanceof JwtAuthenticationToken token
				&& isMissing(token)) {
			throw new ApiException(HttpStatus.FORBIDDEN, "CONSENT_REQUIRED");
		}
		return true;
	}

	private boolean isMissing(JwtAuthenticationToken token) {
		try {
			return consents.isMissing(UUID.fromString(token.getToken().getSubject()),
					Role.valueOf(token.getToken().getClaimAsString("role")));
		}
		catch (IllegalArgumentException | NullPointerException e) {
			return false; // malformed claims: CurrentUserArgumentResolver answers 401
		}
	}

}
