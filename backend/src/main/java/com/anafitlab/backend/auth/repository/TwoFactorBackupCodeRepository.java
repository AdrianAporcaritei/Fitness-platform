package com.anafitlab.backend.auth.repository;

import java.util.Optional;
import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import com.anafitlab.backend.auth.entity.TwoFactorBackupCode;

public interface TwoFactorBackupCodeRepository extends JpaRepository<TwoFactorBackupCode, UUID> {

	int countByUserIdAndUsedAtIsNull(UUID userId);

	Optional<TwoFactorBackupCode> findByUserIdAndCodeHashAndUsedAtIsNull(UUID userId, String codeHash);

	/** Flushes first: the code that allowed the deletion may just have been marked as used. */
	@Modifying(flushAutomatically = true)
	@Query("DELETE FROM TwoFactorBackupCode c WHERE c.userId = :userId")
	void deleteAllForUser(@Param("userId") UUID userId);

}
