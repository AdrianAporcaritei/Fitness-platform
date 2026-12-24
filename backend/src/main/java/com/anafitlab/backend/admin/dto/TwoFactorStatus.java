package com.anafitlab.backend.admin.dto;

public record TwoFactorStatus(boolean enabled, int backupCodesLeft) {
}
