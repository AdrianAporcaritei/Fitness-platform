package com.anafitlab.backend.auth.service;

import java.util.UUID;

/** Published inside the suspending transaction; listen AFTER_COMMIT. */
public record AccountSuspended(UUID userId) {
}
