package com.anafitlab.backend.auth.service;

import org.springframework.context.ApplicationEventPublisher;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.auth.dto.DeleteAccountRequest;
import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.repository.AccountDeletionQueries;
import com.anafitlab.backend.client.entity.CoachClient;
import com.anafitlab.backend.client.repository.CoachClientRepository;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.ratelimit.RateLimitProperties;
import com.anafitlab.backend.common.ratelimit.RateLimiter;
import com.anafitlab.backend.common.security.CurrentUser;

import jakarta.persistence.EntityManager;

/** Permanent self-deletion of a client account. */
@Service
public class AccountDeletionService {

	private final CurrentUserAccounts accounts;
	private final AccountDeletionQueries queries;
	private final CoachClientRepository links;
	private final AccountEmails emails;
	private final RateLimiter rateLimiter;
	private final RateLimitProperties limits;
	private final PasswordEncoder passwordEncoder;
	private final ApplicationEventPublisher events;
	private final EntityManager entityManager;

	AccountDeletionService(CurrentUserAccounts accounts, AccountDeletionQueries queries, CoachClientRepository links,
			AccountEmails emails, RateLimiter rateLimiter, RateLimitProperties limits,
			PasswordEncoder passwordEncoder, ApplicationEventPublisher events, EntityManager entityManager) {
		this.accounts = accounts;
		this.queries = queries;
		this.links = links;
		this.emails = emails;
		this.rateLimiter = rateLimiter;
		this.limits = limits;
		this.passwordEncoder = passwordEncoder;
		this.events = events;
		this.entityManager = entityManager;
	}

	@Transactional
	public void deleteClient(CurrentUser current, DeleteAccountRequest request) {
		// Lock before reading, so a deletion that waited here finds the user gone and answers 401.
		queries.lockUser(current.id());
		AppUser user = accounts.require(current);
		if (user.getRole() != Role.CLIENT) {
			throw new ApiException(HttpStatus.FORBIDDEN, "ACCOUNT_DELETION_NOT_ALLOWED");
		}
		rateLimiter.hit(AuthService.LOGIN_EMAIL_BUCKET, user.getEmail(), limits.loginEmail().limit());
		if (!passwordEncoder.matches(request.password(), user.getPasswordHash())) {
			throw new ApiException(HttpStatus.BAD_REQUEST, "INVALID_CURRENT_PASSWORD");
		}
		rateLimiter.refund(AuthService.LOGIN_EMAIL_BUCKET, user.getEmail());
		emails.sendAccountDeleted(user);
		CoachClient link = links.findCurrentByClientId(user.getId()).orElse(null);
		AccountDeleted deleted = new AccountDeleted(user.getId(), link == null ? null : link.getCoachId(),
				link == null ? null : link.getId());
		entityManager.detach(user);
		queries.deleteInvitesUsedBy(deleted.userId());
		queries.clearAuditIps(deleted.userId());
		queries.clearAuditEntityIds(deleted.userId());
		queries.deleteUser(deleted.userId());
		events.publishEvent(deleted);
	}

}
