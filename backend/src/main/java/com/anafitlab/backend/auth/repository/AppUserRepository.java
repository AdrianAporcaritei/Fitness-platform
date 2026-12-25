package com.anafitlab.backend.auth.repository;

import java.util.Optional;
import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import com.anafitlab.backend.auth.entity.AppUser;
import com.anafitlab.backend.auth.entity.Role;

import jakarta.persistence.LockModeType;

public interface AppUserRepository extends JpaRepository<AppUser, UUID> {

	Optional<AppUser> findByEmail(String normalizedEmail);

	/** Locks the user row like {@link #findForUpdateById}. A user whose email changed while this waited is not found. */
	@Lock(LockModeType.PESSIMISTIC_WRITE)
	Optional<AppUser> findForUpdateByEmail(String normalizedEmail);

	boolean existsByEmail(String email);

	boolean existsByRole(Role role);

	/** Locks the user row until the transaction ends; used to serialize first writes of a client's data. */
	@Lock(LockModeType.PESSIMISTIC_WRITE)
	Optional<AppUser> findForUpdateById(UUID id);

	/**
	 * Locks the user row until the transaction ends without loading it, so an AppUser already read in the
	 * transaction keeps its state and its pending changes. As strong as {@link #findForUpdateById}: inserts that
	 * reference the user do not wait for it.
	 */
	@Query(value = "SELECT id FROM app_user WHERE id = :id FOR NO KEY UPDATE", nativeQuery = true)
	Optional<UUID> lockRow(@Param("id") UUID id);

	/**
	 * The lock an update of the email takes, because the column has a unique index. Unlike {@link #lockRow}, inserts
	 * that reference the user wait for it.
	 */
	@Query(value = "SELECT id FROM app_user WHERE id = :id FOR UPDATE", nativeQuery = true)
	Optional<UUID> lockRowForEmailUpdate(@Param("id") UUID id);

}
