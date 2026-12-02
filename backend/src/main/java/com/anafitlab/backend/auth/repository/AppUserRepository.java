package com.anafitlab.backend.auth.repository;

import java.util.Optional;
import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;

import jakarta.persistence.LockModeType;

public interface AppUserRepository extends JpaRepository<AppUser, UUID> {

	Optional<AppUser> findByEmail(String normalizedEmail);

	boolean existsByEmail(String email);

	boolean existsByRole(Role role);

	/** Locks the user row until the transaction ends; used to serialize first writes of a client's data. */
	@Lock(LockModeType.PESSIMISTIC_WRITE)
	Optional<AppUser> findForUpdateById(UUID id);

}
