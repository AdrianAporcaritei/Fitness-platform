package com.anafitlab.backend.auth.service;

import java.time.Clock;
import java.util.Set;
import java.util.UUID;

import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.auth.dto.LegalConsentRequest;
import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.ConsentType;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.repository.UserConsentQueries;
import com.anafitlab.backend.common.error.ApiException;

/** Which legal texts a user must accept, and whether they have (decision #60). */
@Service
public class ConsentService {

	/**
	 * Version of the terms and privacy policy. Change it together with {@code legalVersion} in the app
	 * (app/lib/features/legal/legal_texts.dart) when a new text needs a new acceptance: every user is asked again.
	 */
	public static final String CURRENT_VERSION = "2026-12-23";

	private final UserConsentQueries consents;
	private final Clock clock;

	ConsentService(UserConsentQueries consents, Clock clock) {
		this.consents = consents;
		this.clock = clock;
	}

	public boolean isMissing(UUID userId, Role role) {
		Set<ConsentType> required = requiredFor(role);
		return !required.isEmpty() && consents.isMissingAny(userId, required, CURRENT_VERSION);
	}

	/** Refuses the whole request unless every consent the role needs is given for the current texts. */
	@Transactional(propagation = Propagation.MANDATORY)
	public void accept(AppUser user, LegalConsentRequest request) {
		if (!CURRENT_VERSION.equals(request.version())) {
			throw new ApiException(HttpStatus.CONFLICT, "CONSENT_OUTDATED");
		}
		Set<ConsentType> required = requiredFor(user.getRole());
		if (!request.terms() || (required.contains(ConsentType.HEALTH_DATA) && !request.healthData())) {
			throw new ApiException(HttpStatus.BAD_REQUEST, "CONSENT_REQUIRED");
		}
		required.forEach(
				type -> consents.record(user.getId(), type, CURRENT_VERSION, user.getLocale(), clock.instant()));
	}

	private static Set<ConsentType> requiredFor(Role role) {
		return switch (role) {
			case CLIENT -> Set.of(ConsentType.TERMS, ConsentType.HEALTH_DATA);
			case COACH -> Set.of(ConsentType.TERMS);
			case ADMIN -> Set.of();
		};
	}

}
