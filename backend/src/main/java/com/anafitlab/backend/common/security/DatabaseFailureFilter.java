package com.anafitlab.backend.common.security;

import java.io.IOException;

import org.springframework.dao.DataAccessException;
import org.springframework.web.filter.OncePerRequestFilter;
import org.springframework.web.servlet.HandlerExceptionResolver;

import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

/**
 * Answers a database failure in the security filters (the {@link SuspendedUsers} lookup) with the API's usual 500.
 * Left alone, it reaches Tomcat's {@code /error} dispatch, which the security chain answers with 401: the app would
 * take the token for a bad one and sign the user out. Not a bean, or it would also run outside the security chain.
 */
class DatabaseFailureFilter extends OncePerRequestFilter {

	private final HandlerExceptionResolver exceptions;

	DatabaseFailureFilter(HandlerExceptionResolver exceptions) {
		this.exceptions = exceptions;
	}

	@Override
	protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain chain)
			throws ServletException, IOException {
		try {
			chain.doFilter(request, response);
		}
		catch (DataAccessException ex) {
			if (response.isCommitted() || exceptions.resolveException(request, response, null, ex) == null) {
				throw ex;
			}
		}
	}

}
