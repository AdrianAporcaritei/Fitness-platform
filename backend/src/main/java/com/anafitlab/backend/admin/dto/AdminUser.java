package com.anafitlab.backend.admin.dto;

import java.time.Instant;
import java.util.UUID;

import com.anafitlab.backend.auth.entity.UserStatus;

/**
 * Everything the admin sees about an account: never health data or content.
 *
 * @param clientCount coaches only
 * @param currentCoach clients only
 */
public record AdminUser(UUID id, String email, String firstName, String lastName, AdminUserRole role, UserStatus status,
		String locale, Instant createdAt, Instant emailVerifiedAt, Instant lastActiveAt, Integer clientCount,
		AdminCurrentCoach currentCoach) {
}
