package com.anafitlab.backend.auth.service;

/** Whether two-factor login applies to an account, and how many backup codes are still unused. */
public record TwoFactorState(boolean enabled, int backupCodesLeft) {
}
