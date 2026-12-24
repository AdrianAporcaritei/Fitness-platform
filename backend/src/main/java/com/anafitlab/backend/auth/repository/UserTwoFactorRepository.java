package com.anafitlab.backend.auth.repository;

import java.util.Optional;
import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import com.anafitlab.backend.auth.entity.UserTwoFactor;

import jakarta.persistence.LockModeType;

public interface UserTwoFactorRepository extends JpaRepository<UserTwoFactor, UUID> {

	Optional<UserTwoFactor> findByUserId(UUID userId);

	/**
	 * Row lock: requests carrying the same code are serialized, so exactly one can use it up. Must be the first read
	 * of the row in the transaction, because an already loaded entity is not refreshed.
	 */
	@Lock(LockModeType.PESSIMISTIC_WRITE)
	Optional<UserTwoFactor> findForUpdateByUserId(UUID userId);

	/**
	 * Stores a key that is not confirmed yet, replacing an earlier unconfirmed one. One statement, so it cannot
	 * replace a key that is being confirmed at the same time.
	 * @return 0 if two-factor login is already on; nothing changed then
	 */
	@Modifying
	@Query(nativeQuery = true, value = """
			INSERT INTO user_two_factor (user_id, secret_encrypted) VALUES (:userId, :secretEncrypted)
			ON CONFLICT (user_id) DO UPDATE SET secret_encrypted = excluded.secret_encrypted, updated_at = now()
			WHERE user_two_factor.enabled_at IS NULL
			""")
	int startSetup(@Param("userId") UUID userId, @Param("secretEncrypted") String secretEncrypted);

}
