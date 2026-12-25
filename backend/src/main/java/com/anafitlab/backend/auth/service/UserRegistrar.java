package com.anafitlab.backend.auth.service;

import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;
import com.anafitlab.backend.auth.entity.UserStatus;
import com.anafitlab.backend.auth.repository.AppUserRepository;
import com.anafitlab.backend.auth.util.EmailNormalizer;
import com.anafitlab.backend.common.error.ApiException;
import com.anafitlab.backend.common.error.ConstraintViolations;

/** Creates PENDING accounts, for coach and client signup, and keeps emails unique for whoever sets one. */
@Component
public class UserRegistrar {

	private static final String EMAIL_CONSTRAINT = "uq_app_user_email";

	private final AppUserRepository users;
	private final PasswordEncoder encoder;

	UserRegistrar(AppUserRepository users, PasswordEncoder encoder) {
		this.users = users;
		this.encoder = encoder;
	}

	@Transactional(propagation = Propagation.MANDATORY)
	public AppUser register(Role role, NewUser fields) {
		String email = EmailNormalizer.normalize(fields.email());
		requireFree(email);
		AppUser user = new AppUser();
		user.setEmail(email);
		user.setPasswordHash(encoder.encode(fields.password()));
		user.setRole(role);
		user.setFirstName(fields.firstName());
		user.setLastName(fields.lastName());
		user.setLocale(fields.locale());
		user.setTimezone(fields.timezone());
		user.setStatus(UserStatus.PENDING);
		return saveWithUniqueEmail(user);
	}

	/** 409 EMAIL_TAKEN if the (normalized) email belongs to an account. */
	void requireFree(String email) {
		if (users.existsByEmail(email)) {
			throw emailTaken();
		}
	}

	/** Saves a new user or a changed email. The unique constraint decides a race that {@link #requireFree} missed. */
	AppUser saveWithUniqueEmail(AppUser user) {
		try {
			return users.saveAndFlush(user);
		}
		catch (DataIntegrityViolationException e) {
			if (ConstraintViolations.violates(e, EMAIL_CONSTRAINT)) {
				throw emailTaken();
			}
			throw e;
		}
	}

	private static ApiException emailTaken() {
		return new ApiException(HttpStatus.CONFLICT, "EMAIL_TAKEN");
	}

}
