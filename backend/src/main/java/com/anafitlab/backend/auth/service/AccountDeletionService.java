package com.anafitlab.backend.auth.service;

import java.util.UUID;

import org.springframework.context.ApplicationEventPublisher;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.auth.dto.DeleteAccountRequest;
import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.repository.AccountDeletionQueries;
import com.anafitlab.backend.auth.repository.AppUserRepository;
import com.anafitlab.backend.client.entity.CoachClient;
import com.anafitlab.backend.client.repository.CoachClientRepository;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.ratelimit.RateLimitProperties;
import com.anafitlab.backend.common.ratelimit.RateLimiter;
import com.anafitlab.backend.common.security.CurrentUser;

import jakarta.persistence.EntityManager;

/** Permanent deletion of a client account, by the client or by an admin. */
@Service
public class AccountDeletionService {

	private final CurrentUserAccounts accounts;
	private final AppUserRepository users;
	private final AccountDeletionQueries queries;
	private final CoachClientRepository links;
	private final AccountEmails emails;
	private final RateLimiter rateLimiter;
	private final RateLimitProperties limits;
	private final PasswordEncoder passwordEncoder;
	private final ApplicationEventPublisher events;
	private final EntityManager entityManager;

	AccountDeletionService(CurrentUserAccounts accounts, AppUserRepository users, AccountDeletionQueries queries,
			CoachClientRepository links, AccountEmails emails, RateLimiter rateLimiter, RateLimitProperties limits,
			PasswordEncoder passwordEncoder, ApplicationEventPublisher events, EntityManager entityManager) {
		this.accounts = accounts;
		this.users = users;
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
		requirePassword(user, request.password());
		emails.sendAccountDeleted(user);
		delete(user);
	}

	/** The admin confirms with their own password. An ADMIN account is answered like an unknown id. */
	@Transactional
	public void deleteClientAsAdmin(CurrentUser admin, UUID clientId, DeleteAccountRequest request) {
		queries.lockUser(clientId);
		AppUser user = users.findById(clientId).filter(u -> u.getRole() != Role.ADMIN)
			.orElseThrow(() -> new ApiException(HttpStatus.NOT_FOUND, "USER_NOT_FOUND"));
		if (user.getRole() != Role.CLIENT) {
			throw new ApiException(HttpStatus.CONFLICT, "ACCOUNT_DELETION_NOT_ALLOWED");
		}
		requirePassword(accounts.require(admin), request.password());
		emails.sendAccountDeletedByAdmin(user);
		delete(user);
	}

	/** Wrong passwords count towards the login limit. */
	private void requirePassword(AppUser user, String password) {
		rateLimiter.hit(AuthService.LOGIN_EMAIL_BUCKET, user.getEmail(), limits.loginEmail().limit());
		if (!passwordEncoder.matches(password, user.getPasswordHash())) {
			throw new ApiException(HttpStatus.BAD_REQUEST, "INVALID_CURRENT_PASSWORD");
		}
		rateLimiter.refund(AuthService.LOGIN_EMAIL_BUCKET, user.getEmail());
	}

	/** The caller holds the lock on the user row. */
	private void delete(AppUser user) {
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
