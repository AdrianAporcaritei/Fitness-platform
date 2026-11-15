package com.anafitlab.backend.common.error;

import java.util.Collections;
import java.util.List;
import java.util.Locale;
import java.util.UUID;

import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationToken;
import org.springframework.stereotype.Component;

import jakarta.servlet.http.HttpServletRequest;

/**
 * The single place that decides which locale an error message uses: the authenticated user's locale when the
 * request carries a valid access token, otherwise Accept-Language ({@code ro} or {@code en}, default {@code en}).
 */
@Component
public class RequestLocaleResolver {

	private static final List<String> SUPPORTED = List.of("ro", "en");

	private final UserLocaleLookup users;

	RequestLocaleResolver(UserLocaleLookup users) {
		this.users = users;
	}

	public Locale resolve(HttpServletRequest request) {
		Locale userLocale = authenticatedUserLocale();
		return userLocale != null ? userLocale : fromAcceptLanguage(request);
	}

	/**
	 * The language of response content (not error messages): the first supported language in Accept-Language when
	 * the header names one, otherwise the same as {@link #resolve}.
	 */
	public Locale resolveContentLanguage(HttpServletRequest request) {
		Locale requested = requestedLanguage(request);
		return requested != null ? requested : resolve(request);
	}

	private Locale authenticatedUserLocale() {
		Authentication authentication = SecurityContextHolder.getContext().getAuthentication();
		if (!(authentication instanceof JwtAuthenticationToken token)) {
			return null;
		}
		String subject = token.getToken().getSubject();
		if (subject == null) {
			return null;
		}
		try {
			return users.localeOf(UUID.fromString(subject)).filter(SUPPORTED::contains).map(Locale::forLanguageTag)
					.orElse(null);
		}
		catch (RuntimeException e) {
			// a failing lookup must not turn an error response into a second failure
			return null;
		}
	}

	private static Locale fromAcceptLanguage(HttpServletRequest request) {
		Locale requested = requestedLanguage(request);
		return requested != null ? requested : Locale.ENGLISH;
	}

	/** The first supported language named by Accept-Language, or null when the header is absent or names none. */
	private static Locale requestedLanguage(HttpServletRequest request) {
		if (request.getHeader("Accept-Language") == null) {
			return null;
		}
		for (Locale candidate : Collections.list(request.getLocales())) {
			if (SUPPORTED.contains(candidate.getLanguage())) {
				return Locale.forLanguageTag(candidate.getLanguage());
			}
		}
		return null;
	}

}
